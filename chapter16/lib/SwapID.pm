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
    my $db_name = shift;
    my $dbh     = db_handle($db_name);
    my $sql     = <<'SQL';
SELECT media.id, media.license_id
FROM media
JOIN licenses ON media.license_id = licenses.id
WHERE licenses.name = ?
SQL

    my $sth = $dbh->prepare($sql);
    my ( $public_domain_ids, $first_id_to_change )  = _push_to_array( 'Public Domain',     $sth );
    my ( $attribution_ids,   $second_id_to_change ) = _push_to_array( 'Attribution CC BY', $sth );


    $sql = 'UPDATE media SET license_id = ? WHERE id = ?';
    $sth = $dbh->prepare($sql);
    try {
        $dbh->begin_work;
        _update_id( $public_domain_ids, $second_id_to_change, $sth );
        _update_id( $attribution_ids,   $first_id_to_change,  $sth );
        $dbh->commit;
    }
    catch {
        $dbh->rollback;
        croak "Could not transfer";
    }
}

sub _push_to_array {
    my ( $column, $sth ) = @_;
    my ( @array_to_push, $id_to_change );
    $sth->execute($column);
    while ( my $row = $sth->fetchrow_hashref ) {
        push @array_to_push, $row->{id};
        $id_to_change = $row->{license_id};
    }
    return \@array_to_push, $id_to_change;
}

sub _update_id {
    my ( $array_to_change, $id_to_change, $sth ) = @_;
    foreach my $id ( $array_to_change->@* ) {
        $sth->execute( $id_to_change, $id );
    }
}

1;
