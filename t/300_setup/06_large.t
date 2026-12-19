use strict;
use warnings;
use utf8;
use Test::More;
use File::Spec;
use FindBin;
use lib File::Spec->catdir($FindBin::Bin, '../..');
use t::Util;
use t::TestFlavor;
use Test::Requires {
	'Mouse'             => '0.95', # Mouse::Util
	'Teng'                            => '0.18',
	'DBD::SQLite'                     => '1.33',
    'Plack::Session'                  => '0.14',
    'Module::Find'                    => '0.10',
    'Test::WWW::Mechanize::PSGI'      => 0,
    'Module::Functions'               => '0',
    'HTML::FillInForm::Lite'          => 0,
    'Router::Boom'                    => '0.03',
    'Plack::Middleware::ReverseProxy' => 0,
    'Plack::Middleware::Session'      => 0,
};

plan skip_all => 'this test requires "sqlite3" command'
  if system("sqlite3 -version") != 0;

test_flavor(sub {
    ok(!-e 'xxx');
    ok(!-e 'yyy');
    my @files = (<Amon2::*>);
    is(0+@files, 0);

    system('sqlite3 db/test.db < sql/sqlite.sql');
    system('sqlite3 db/development.db < sql/sqlite.sql');

    for my $dir (qw(tmpl/ tmpl/web tmpl/admin/ static/web static/admin)) {
        ok(-d $dir, $dir);
    }
	for my $file (qw(Build.PL lib/My/App.pm t/Util.pm .proverc tmpl/web/error.tx tmpl/admin/error.tx)) {
		ok(-f $file, "$file exists");
	}
    for my $f (qw(lib/My/App/PC.pm lib/My/App/PC/ tmpl/index.tx)) {
        ok(!-e $f, "There is no $f");
    }

    for my $type (qw(web admin)) {
        my $f = "script/my-app-${type}-server";
        my $buff = << "...";
\$SIG{__WARN__} = sub { return if \$_[0] =~ /deprecated/i; die 'Warned! ' . shift };
@{[slurp($f)]}
...
        open my $fh, '>', $f;
        print $fh $buff;
        close $fh;
    }

    subtest 'view config is not shared between monikers' => sub {
        # A 'Text::Xslate' section in the config used to be modified in place,
        # so the first view's template path leaked into the other monikers.
        for my $env (qw(development test)) {
            my $f = "config/${env}.pl";
            my $src = slurp($f);
            $src =~ s/\+\{\n/+{\n    'Text::Xslate' => +{},\n/ or die "Cannot patch $f";
            open my $fh, '>', $f or die $!;
            print $fh $src;
            close $fh;
        }
        local @INC = ('lib', @INC);
        require My::App;
        require My::App::Web;
        require My::App::Admin;
        # Loading the config through the base class first makes every
        # moniker class share the same config hash.
        My::App->config;
        my $web   = My::App::Web::View->make_instance('My::App::Web');
        my $admin = My::App::Admin::View->make_instance('My::App::Admin');
        like($web->{path}->[0],   qr{tmpl/web\z},   'web view uses tmpl/web');
        like($admin->{path}->[0], qr{tmpl/admin\z}, 'admin view uses tmpl/admin');
    };

    subtest 'test web' => sub {
        my $app = Plack::Util::load_psgi("script/my-app-web-server");
        my $mech = Test::WWW::Mechanize::PSGI->new(app => $app);
        my $res = $mech->get('http://localhost/');
        is($res->code, 200);
        like($res->decoded_content,qr(static/css/main.css\?t=\d{10}),'fuction static_file success');
    };

    subtest 'admin' => sub {
        my $app = Plack::Util::load_psgi("script/my-app-admin-server");
        my $mech = Test::WWW::Mechanize::PSGI->new(app => $app);
        {
            my $res = $mech->get('http://localhost/');
            is($res->code, 401);
        }
        {
            $mech->credentials('localhost:80', 'restricted area', 'admin', 'admin');
            my $res = $mech->get('http://localhost/');
            is($res->code, 200);
        };
    };

    like(slurp('tmpl/web/include/layout.tx'), qr{xsrf-token\.js}, 'loads xsrf-token.js');
}, 'Large');

done_testing;
