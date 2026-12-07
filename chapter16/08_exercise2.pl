use strict;
use warnings;
use lib 'lib';
use SwapID 'swap_id';
use Data::Dumper;
use MyDatabase 'db_handle';

my $dbh = db_handle('rights.db');
swap_id($dbh);
