#!/usr/bin/perl -w
use strict;

#
# Nightly Bob Test Script
#

#
# This script runs the BOB nightly checkout, build, and test suite on one
# computer. It is designed to be invoked remotely by the integrated testing
# system.
#
# Usage:
#    ./testbob-local-phase1.pl 
#

our $arch;                  # Architecture

our $global_homedir;        # Home directory (from pwd)
our $global_testdir;        # Test directory ( ./__bob-testsuite )

#
# Other variables
#
my $rc;

#
# Environment detection
#

$arch = `uname -s`;
chomp( $arch );
our $prefix = "testbob-phase1-$arch";
$global_homedir = `pwd`;
chomp( $global_homedir );
$global_homedir =~ s/\/\//\//g;

# Print the environment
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
    print "prefix: Running testing target $target\n";
    print "***************************************";
    print "***************************************\n";
    print "\n";

    $global_testdir = $global_homedir . "/" . $target;
    print "$prefix: Running testing target $target\n";
    print "$prefix:   Home directory is $global_homedir\n";
    print "$prefix:   Test directory is $global_testdir\n";

    #
    # Preprocessing: We want to know what changed from the last retrieval.
    # If an old source directory exists, rename it. Then get the new one and
    # count the differences.
    #

    # If the old source code exists, remove it
    chdir "$global_homedir" or
        die "$prefix: Cannot change to $global_homedir\n";
    print "$prefix: Removing archived copy of source tree\n";
    if( -e( "$target-previous" ))
    {
        system "rm -rf $target-previous";
        print "$prefix: ...removed $target-previous\n";
    }

    # If we have a previous copy, rename it
    chdir "$global_homedir" or
        die "$prefix: Cannot change to $global_homedir\n";
    print "$prefix: Archiving previously checked out version of source\n";
    if( -e( "$target" ) )
    {
        $rc = 0xffff & system "mv $target $target-previous";
        print "$prefix: ...moved $target to $target-previous\n";
        if( $rc != 0 )
        {
            die "$prefix: Could not archive source code, failing\n";
        }
    }

    # Check out a new copy of the source
    print "$prefix: Checking out new source code, please wait...\n";
    $rc = 0xffff & system "cvs -q co $target > /dev/null";
    $rc = $rc / 256;
    if( $rc != 0 )
    {
        print "$prefix: cvs checkout returned $rc\n";
        die "$prefix: Could not check out source code, failing\n";
    }
    print "$prefix: Source check out complete\n";

    # If possible, compare
    print "$prefix: Performing comparison with previous source code\n";
    if( -e( "$target-previous" ) )
    {

        my $fh;
        my $cvsfh;
        my $print_flag = 0;

        open( $fh, "diff -r $target $target-previous |" );
        while( <$fh> )
        {
            chomp;
            next unless m/^diff -r/;   # Discard not-a-filename lines
            next if m/CVS/;            # Discard any CVS changes

            # Get the filenames without the paths
            (my $file1, my $file2 ) = 
                ($_ =~ m/^diff\s-r\s$target\/(.*)\s$target-previous\/(.*)$/);

            # Print the differences
            if( $print_flag == 0 )
            {
                $print_flag = 1;
                print "$prefix: Found changes in files:\n";
            }
            print "filechange>  * $file1\n";

            # Now, do a CVS diff!
            my $linecount = 0;
            open( $cvsfh, "cvs log $target/$file1 |" );
            while( <$cvsfh> )
            {
                # Skip to the revision lines
                next unless m/^revision/;

                # We only want to print 4 history lines
                $linecount++;
                next if( $linecount >= 4 );

                # Get the revision number
                (my $cvs_revision) = ( $_ =~ /^revision\s(.*)/ );

                # Get and parse the next line
                $_ = <$cvsfh>;
                chomp $_;
                (my $cvs_date, my $cvs_author) = 
                    ( $_ =~ m/date:\s(.*);\s+author:\s(\w+);/);
                    
                # Print out the history
                print "filechange>      revision ";
                printf "%-5s ", $cvs_revision;
                print " $cvs_date  ";
                printf "%-10s", $cvs_author;
                print "\n";
            }
            close( $cvsfh );
        }
        close( $fh );
    } 
    print "\n";

    #
    # Now, run the test environment 
    #
    print "Changing to $global_testdir/tests\n";
    chdir "$global_testdir/tests" or 
        die "$prefix: Could not change to tests directory for autobuildrun, " . 
            "failing\n";

    print "$prefix: Running ./autobuildrun...\n";
    $rc = 0xffff & system "./autobuildrun.pl";
    if( $rc != 0 )
    {
        die "$prefix: autobuildrun failed\n";
    }
    print "$prefix: autobuildrun complete\n";
    print "\n\n";

}


# That's it for the run phase. We'll come back later to compare the results
print "$prefix: Build and run stage complete.\n";
print "$prefix: Use the test script to analyze results.\n";
print "$prefix: done\n\n";

