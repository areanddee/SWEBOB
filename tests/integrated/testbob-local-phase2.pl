#!/usr/bin/perl -w
use strict;

#
# Nightly BOB Test Script
#

# 
# This is the second half of the SEAM nightly test script. The first phase
# checks out the code, builds, and runs the test suite. This script goes back
# and examines the results.
#

our $arch;                  # Architecture

our $global_homedir;        # Home directory
our $global_testdir;        # Testing directory


#
# Other variables
#
my $rc;

#
# Environment detection
#

$arch = `uname -s`;
chomp( $arch );
our $prefix = "testbob-phase2-$arch";

$global_homedir = `pwd`;
chomp( $global_homedir );
$global_homedir =~ s/\/\//\//g;

print "$prefix: Starting nightly BOB test script\n";
print "$prefix:   Architecture is $arch\n";
print "\n";


#
# Run the whole testing thing for each of multiple BOB projects
#
foreach my $target ( "swbob", "pebob" )
{

    #
    # Update and display path variables
    #
    print "***************************************";
    print "***************************************\n";
    print "$prefix: Running testing target $target\n";
    print "***************************************";
    print "***************************************\n";

    print "\n";
    $global_testdir = $global_homedir . "/" . $target;
    print "$prefix: Running testing target $target\n";
    print "$prefix:   Home directory is $global_homedir\n";
    print "$prefix:   Test directory is $global_testdir\n";

    #
    # Now, run the test environment 
    #
    print "Changing to $global_testdir/tests\n";
    chdir "$global_testdir/tests" or 
        die "$prefix: Could not change to tests directory for autobuildrun, " . 
            "failing\n";

    print "$prefix: Running ./autotest...\n";
    $rc = 0xffff & system "./autotest.pl";
    if( $rc != 0 )
    {
        die "$prefix: autotest failed\n";
    }
    print "$prefix: autotest complete\n";
    print "\n\n";

}


# That's it for the run phase. We'll come back later to compare the results
print "$prefix: done\n\n";


