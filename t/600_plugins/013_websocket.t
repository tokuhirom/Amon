use strict;
use warnings;
use utf8;
use Test::More;
use Test::Requires 'Twiggy', 'Protocol::WebSocket::Handshake::Client';
use Test::Requires {
    'Protocol::WebSocket' => '0.00906',
};
use Test::TCP;
use AnyEvent;
use AnyEvent::Handle;
use AnyEvent::Socket;
use Protocol::WebSocket;
use Twiggy::Server;

use_ok 'Amon2::Plugin::Web::WebSocket';

use Amon2;
{
    package MyApp::Web;
    use parent qw/ Amon2 Amon2::Web /;
    use Test::More;
    __PACKAGE__->load_plugin('Amon2::Plugin::Web::WebSocket');

    sub dispatch {
        my $c = shift;

        $c->websocket( sub {
                my $ws = shift;

                $ws->on_receive_message( sub {
                        my ($c, $message) = @_;
                        ok $c;
                        isa_ok $c, 'Amon2::Web';
                        is $message, 'client-send';

                        $ws->call_eof($c);
                        $ws->call_error($c);
                        $ws->send_message('server-send');
                    },
                );
                $ws->on_eof(sub {
                        my ($c) = @_;
                        ok $c;
                        isa_ok $c, 'Amon2::Web';
                    },
                );
                $ws->on_error(sub {
                        my ($c) = @_;
                        ok $c;
                        isa_ok $c, 'Amon2::Web';

                        AE::cv->send;
                    },
                );
            },
        );
    }
}

my $client = sub {
    my ($host, $port) = @_;
    my $cv = AE::cv;
    my $hs = Protocol::WebSocket::Handshake::Client->new(url => "ws://$host:$port");
    my $frame = Protocol::WebSocket::Frame->new;
    my $handle; $handle = AnyEvent::Handle->new(
        connect => [$host, $port],
        on_connect => sub {
            $handle->push_write($hs->to_string);
        },
    );

    # The handshake response and the server's frame can arrive split or
    # together in any combination of reads, so parse incrementally instead
    # of assuming one read per message.
    $handle->on_read( sub {
            my $h = shift;
            unless ($hs->is_done) {
                $hs->parse($h->{rbuf});
                die $hs->error if $hs->error;
                return unless $hs->is_done;
                ok 1, 'handshake done';
                $h->push_write(Protocol::WebSocket::Frame->new('client-send')->to_bytes);
            }

            $frame->append($h->{rbuf});
            if (defined(my $message = $frame->next)) {
                is $message, 'server-send';
                $cv->send;
                undef $handle;
            }
        },
    );

    $cv->recv;
};

my $host = '127.0.0.1';
test_tcp(
    client => sub {
        my $port = shift;
        $client->($host, $port);
    },
    server => sub {
        my $port = shift;
        my $app    = MyApp::Web->to_app( );
        my $twiggy = Twiggy::Server->new(
            host => $host,
            port => $port,
        );
        $twiggy->register_service($app);

        AE::cv->recv;
    },
);

done_testing;
