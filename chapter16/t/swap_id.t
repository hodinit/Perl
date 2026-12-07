use Test2::V0;
use lib 'lib';
use MyDatabase 'db_handle';
use SwapID 'swap_id';
use DBD::Mock::Session::GenerateFixtures;

my %args;
if ( $ENV{GENERATE_FIXTURES} == 1 ) {
    %args = ( dbh => db_handle('rights.db') );
}
my $mock = DBD::Mock::Session::GenerateFixtures->new( \%args );
my $dbh  = $mock->get_dbh();

is( dies { swap_id($dbh) }, undef, 'swap completed without errors' );
done_testing;
