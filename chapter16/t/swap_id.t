use Test2::V0;
use lib 'lib';
use MyDatabase 'db_handle';
use SwapID 'swap_id';
use DBD::Mock::Session::GenerateFixtures;
use Sub::Override;

my ( $mock, $override );
if ( $ENV{GENERATE_FIXTURES} == 1 ) {
    $mock = DBD::Mock::Session::GenerateFixtures->new( { dbh => db_handle('rights.db') } );
}
else {
    $mock     = DBD::Mock::Session::GenerateFixtures->new();
    $override = Sub::Override->new( 'SwapID::db_handle' => sub { return $mock->get_dbh() } );
}

is( dies { swap_id('rights.db') }, undef, 'swap completed without errors' );
done_testing;
