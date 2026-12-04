package SwapID;

use strict;
use warnings;
use lib 'lib';
use MyDatabase 'db_handle';
use DBI;
use Try::Tiny;
use Carp 'croak';
use Exporter::NoWork;

sub swap_id {
    my $dbh = db_handle(shift);
    my $sql = <<'SQL';
SELECT media.id, media.license_id
FROM media
JOIN licenses ON media.license_id = licenses.id
WHERE licenses.name = ?
SQL

    my $sth = $dbh->prepare($sql);
    my @public_domain_ids;
    my $first_id_to_change;
    $sth->execute('Public Domain');
    while ( my $row = $sth->fetchrow_hashref ) {
        push @public_domain_ids, $row->{id};
        $first_id_to_change = $row->{license_id};
    }

    my @attribution_ids;
    my $second_id_to_change;
    $sth->execute('Attribution CC BY');
    while ( my $row = $sth->fetchrow_hashref ) {
        push @attribution_ids, $row->{id};
        $second_id_to_change = $row->{license_id};
    }

    $sql = 'UPDATE media SET license_id = ? WHERE id = ?';
    $sth = $dbh->prepare($sql);
    try {
        $dbh->begin_work;
        foreach my $id (@public_domain_ids) {
            $sth->execute( $second_id_to_change, $id );
        }
        foreach my $id (@attribution_ids) {
            $sth->execute( $first_id_to_change, $id );
        }
        $dbh->commit;
    }
    catch {
        $dbh->rollback;
        croak "Could not transfer";
    }
}

1;