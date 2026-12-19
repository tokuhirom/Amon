requires 'perl', '5.024';

requires 'Encode';
requires 'Exporter';
requires 'File::Temp';
requires 'Getopt::Long';
requires 'Hash::MultiValue';
requires 'HTML::FillInForm::Lite';
requires 'HTTP::Headers';
requires 'JSON', '2';
requires 'mro';
requires 'parent', '0.223';
requires 'Plack', '0.9982';
requires 'Plack::Request';
requires 'Plack::Response';
requires 'Plack::Session';
requires 'Plack::Util';
requires 'Pod::Usage';
requires 'Router::Boom', '0.07';
requires 'Scalar::Util';
requires 'Text::Xslate', '2.0010';
requires 'URI', '1.54';
requires 'URI::Escape';
requires 'URI::QueryParam';
requires 'File::Copy::Recursive'; # setup script
requires 'File::ShareDir';
requires 'Module::CPANfile', '0.9020';
requires 'Crypt::SysRandom';
requires 'MIME::Base64';

recommends 'Teng', 0.18;
recommends 'Crypt::SysRandom::XS';

# Websocket support
suggests 'AnyEvent::Handle';
suggests 'Protocol::WebSocket', '0.00906';
suggests 'Protocol::WebSocket::Frame';
suggests 'Protocol::WebSocket::Handshake::Server';

on test => sub {
    requires 'Test::More', '0.98';
    requires 'Test::Requires', '0.06';

    suggests 'File::pushd';
    suggests 'AnyEvent';
    suggests 'AnyEvent::Socket';
    suggests 'App::Prove';
    suggests 'HTTP::Request::Common';
    suggests 'Plack::Builder';
    suggests 'Plack::Middleware::Lint';
    suggests 'Plack::Middleware::Session';
    suggests 'Plack::Test';
    suggests 'Test::TCP';
    suggests 'Tiffany';
    suggests 'Twiggy::Server';
    suggests 'Test::WWW::Mechanize';
    suggests 'App::cpanminus';
    suggests 'File::Which';
    suggests 'DBD::SQLite';
    suggests 'Furl';
    suggests 'Module::Functions';
    suggests 'Text::MicroTemplate::Extended';
    suggests 'Module::Find';
    suggests 'Amon2::Plugin::LogDispatch';
    suggests 'Test::WWW::Mechanize::PSGI';
    suggests 'Plack::Middleware::ReverseProxy';
    suggests 'Starlet';
    suggests 'Router::Simple::Sinatraish';
    suggests 'Amon2::DBI';
    suggests 'Crypt::Rijndael';
};

# Modules the tests load through Test::Requires. Test::Requires dies
# instead of skipping under RELEASE_TESTING, so `minil release` needs all
# of them: install with `cpanm --installdeps --with-develop .`
on develop => sub {
    requires 'AnyEvent';
    requires 'Amon2::DBI';
    requires 'App::Prove';
    requires 'Crypt::Rijndael';
    requires 'DBD::SQLite', '1.33';
    requires 'DBI';
    requires 'File::pushd';
    requires 'File::Temp';
    requires 'File::Which';
    requires 'Furl';
    requires 'HTML::FillInForm::Lite';
    requires 'JSON';
    requires 'LWP::UserAgent';
    requires 'Module::Find', '0.10';
    requires 'Module::Functions';
    requires 'Mouse', '0.95';
    requires 'Plack::Middleware::ReverseProxy';
    requires 'Plack::Middleware::Session';
    requires 'Plack::Session', '0.14';
    requires 'Plack::Session::Store::File';
    requires 'Protocol::WebSocket', '0.00906';
    requires 'Protocol::WebSocket::Handshake::Client';
    requires 'Router::Boom', '0.03';
    requires 'Router::Simple';
    requires 'Router::Simple::Sinatraish';
    requires 'Starlet';
    requires 'Teng', '0.18';
    requires 'Test::TCP';
    requires 'Test::WWW::Mechanize::PSGI';
    requires 'Text::MicroTemplate';
    requires 'Text::MicroTemplate::Extended';
    requires 'Text::MicroTemplate::File';
    requires 'Tiffany';
    requires 'Twiggy';
    requires 'Twiggy::Server';
};
