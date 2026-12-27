#!/usr/bin/perl
# Pretends to be `docker` for the tests. $FAKE_CONTAINERS has a folder for each container, named by its ID, with a file
# for each thing that is known of it, such as `state`, and `home`. Labels are in `label.<name>`. What runs in a
# container runs here, with that home. All it was asked is in `calls`, and what it never may be asked fails.
use strict;
my $all = $ENV{FAKE_CONTAINERS} or die "no containers\n";
sub got { my ($id, $what) = @_; open(my $f, '<', "$all/$id/$what") or return ''; local $/; my $t = <$f> // ""; $t =~ s/\n\z//; $t }
sub json {
    my ($t) = @_;
    $t =~ s/([\\"])/\\$1/g; $t =~ s/\n/\\n/g;
    # `<`, `>` and `&` stay as they are: both engines turn Go's escapes for HTML off, see `formatJSON` in
    # docker/cli/templates/templates.go and `json` in containers/common/pkg/report/template.go.
    "\"$t\"";
}
{ open(my $f, '>>', "$all/calls"); my $words = join(' ', @ARGV); $words =~ s/\n/ /g; print $f "$words\n"; }
if (-e "$all/broken") { print STDERR "Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?\n"; exit 1; }
# What the user has put before.
while (@ARGV && $ARGV[0] =~ /^--/) { shift; shift; }
my $what = shift // '';
# What happens while we look: `ps-2` is run before the second list, and `after-ps-2` once it was printed.
my $lists = 0;
if ($what eq 'ps') { open(my $f, '<', "$all/calls"); $lists = grep { /(^| )ps -a / } <$f>; close $f; system('/bin/sh', "$all/ps-$lists") if -e "$all/ps-$lists"; }
if (-e "$all/hangs") { open(my $f, '>', "$all/pid"); print $f $$; close $f; sleep 300; exit 1; }
if ($what eq 'ps') {
    my $format = '';
    my $stopped = 0;
    my $filter;
    while (@ARGV) { my $a = shift; if ($a eq '--format') { $format = shift } elsif ($a eq '-a') { $stopped = 1 } elsif ($a eq '--filter') { ($filter) = shift =~ /^label=(.+)$/ or die "filter\n" } elsif ($a ne '--no-trunc') { die "ps $a\n" } }
    for my $dir (sort glob("$all/*/")) {
        my ($id) = $dir =~ m{([^/]+)/$};
        next if defined $filter && !-e "$all/$id/label.$filter";
        next if !$stopped && got($id, 'state') ne 'running';
        my $line = $format;
        my %own = (ID => $id, State => got($id, 'state'), Names => got($id, 'names'), Image => got($id, 'image'));
        # One pass, so that nothing in a value is taken for a template.
        $line =~ s/\{\{(json )?(?:\.(\w+)|\(\.Label "([^"]+)"\))\}\}/my $v = defined $2 ? ($own{$2} \/\/ die "field $2\n") : got($id, "label.$3"); $1 ? json($v) : $v/ge;
        print "$line\n";
    }
    close STDOUT;
    system("/bin/sh '$all/after-ps-$lists' >&2") if -e "$all/after-ps-$lists";
    exit 0;
}
if ($what eq 'inspect') {
    my ($format, $id) = ('', '');
    while (@ARGV) { my $a = shift; if ($a eq '--format') { $format = shift } elsif ($a eq '--type') { shift } else { $id = $a } }
    $id ne '' && -d "$all/$id" or die "no such object: $id\n";
    # The whole answer has the environment, and with it passwords.
    my %own = ('{{json .Mounts}}' => got($id, 'mounts') || '[]', '{{.HostConfig.ReadonlyRootfs}}' => got($id, 'readonly') || 'false', '{{json .HostConfig.Init}}' => got($id, 'init') || 'null');
    print(($own{$format} // die "inspect $format\n"), "\n");
    exit 0;
}
if ($what eq 'exec') {
    my $user = '';
    while (@ARGV && $ARGV[0] =~ /^-/) { my $a = shift; if ($a eq '-u') { $user = shift } elsif ($a ne '-i') { die "exec $a\n" } }
    my $id = shift // '';
    if ($id eq '' || !-d "$all/$id") { print STDERR "Error response from daemon: No such container: $id\n"; exit 1 }
    if (got($id, 'state') ne 'running') { print STDERR "Error response from daemon: container $id is not running\n"; exit 1 }
    if (-e "$all/$id/noshell") { print STDERR "OCI runtime exec failed: exec failed: unable to start container process: exec: \"/bin/sh\": stat /bin/sh: no such file or directory\n"; exit 127 }
    %ENV = (HOME => "$all/$id/home", PATH => '/usr/bin:/bin:/usr/sbin:/sbin', CONTAINER_USER => $user, INSIDE => $id);
    chdir "$all/$id/home";
    exec { $ARGV[0] } @ARGV or die "exec: $!\n";
}
if ($what eq 'start') {
    my $id = shift // '';
    $id ne '' && -d "$all/$id" or die "no such container: $id\n";
    if (-e "$all/$id/nostart") { print STDERR "Error response from daemon: port is already allocated\n"; exit 1 }
    open(my $f, '>', "$all/$id/state"); print $f 'running'; close $f;
    print "$id\n";
    exit 0;
}
die "never: $what\n";
