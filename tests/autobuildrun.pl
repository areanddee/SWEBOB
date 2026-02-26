#!/usr/bin/perl -w
use strict;

#
# autobuild.pl
# BOB Automated Testing System
#

# ** Works for both SWBOB and PEBOB without modification **

#
# This script automates the compilation and execution of the standard BOB test
# cases. We do this by following a really bad BOB habit: we copy and modify the
# automatic setup script (/run/setup.pl) using sed! Note that this script is
# designed to work in both swbob and pebob. That is, the script detects which
# variant is running based on the current working directory and selects the
# appropriate test cases.
#

require IO::File;
use TestCases;

##############################################################################
#
# Test Environment Generation Section
#
##############################################################################

# Runtime globals
our $prefix = "autobuildrun"; # Prefix for autobuild output
our $arch;                  # Architecture 
our $cur_dir;               # Current directory: ../__bob/tests
our $base_dir;              # Base directory:    ../__bob
our $run_dir;               # Run directory:     ../__bob/run

# Testing selection
our @test;                 # Array of tests that we will run

# Get the architecture and the current directory
$arch = `uname -s`;
chomp( $arch );
$cur_dir = `pwd`;
chomp( $cur_dir );

#
# Determine the test cases based on which version of BOB we're executing
#
if( $cur_dir =~ m/\/swbob\/tests/ )
{
    $base_dir = $cur_dir;
    $base_dir =~ s/\/tests//;
    @test = ( $TestCases::test_bti );
}
elsif( $cur_dir =~ m/\/pebob\/tests/ )
{
    $base_dir = $cur_dir;
    $base_dir =~ s/\/tests//;
    @test = ( $TestCases::test_ps, $TestCases::test_hs );
}
else
{
    print "$prefix: Current directory $cur_dir is not expected.\n";
    print "Please run ./autobuild.pl from the swbob/tests or pebob/tests ";
    print "directory\n";
    exit 1;
}

# Create the run directory pathname
$run_dir = $base_dir . "/run";
$run_dir =~ s/\/\//\//;

#
# Reconfigure the run scripts with the correct parameters
#

for my $i ( 0 .. $#test )
{

    print "$prefix: Writing test environment $test[$i]{model} ";
    print "$test[$i]{icn}\n";

    # Change to the run directory
    if( !(chdir $run_dir))
    {
        print "$prefix: Could not change to run directory $run_dir\n";
        exit 1; # ERROR
    }

    # 
    # Update the scripts with the correct parameters
    #
    my $command;

#   We used to edit the traditional BOB rungrid, runic, and runbob scripts
#   directly. Now, we edit the new ./setup.pl file instead. These lines are
#   left as an artifact in case someone decides that they prefer using the
#   rungrid, runic, and runbob scripts instead of my new script.
#
#    # Update rungrid
#    $command = "sed 's/set res = .*/set res = $test[$i]{res}/' " .
#        "rungrid > rungrid.$test[$i]{label} ";
#    system $command;
#
#    # Update runic
#    $command = "sed 's/set label = .*/set label = $test[$i]{label}/' runic | " .
#               "sed 's/set icn = .*/set icn = $test[$i]{icn}/' | " . 
#               "sed 's/set res = .*/set res = $test[$i]{res}/' | " .
#               "sed 's/set plev = .*/set plev = $test[$i]{plev}/' " .
#                    "> runic.$test[$i]{label}";
#    system $command;
#
#    # Update runbob
#    $command = "sed 's/set label = .*/set label = $test[$i]{label}/' runbob |" .
#               "sed 's/set icn = .*/set icn = $test[$i]{icn}/' | " .
#               "sed 's/set res = .*/set res = $test[$i]{res}/' | " .
#               "sed 's/set tstd = .*/set tstd = $test[$i]{tstd}/' | " .
#               "sed 's/set ndays = .*/set ndays = $test[$i]{ndays}/' | " . 
#               "sed 's/set delorder = .*/set delorder = " .
#                    "$test[$i]{delorder}/' | " .
#               "sed 's/set nuflag = .*/set nuflag = $test[$i]{nuflag}/' | " .
#               "sed 's/set plev = .*/set plev = $test[$i]{plev}/' " .
#                    "> runbob.$test[$i]{label}";
#    system $command;

    # Derive a title for the generated files
    my $title = "$test[$i]{model}" . "-" . "$test[$i]{icn}";
     
    #
    # Update the setup One Script
    #
    $command = 
        "sed 's/our \$interactive = .*/our \$interactive = 0;/' setup.pl | ".
        "sed 's/our \$label = .*/our \$label = \"$test[$i]{label}\";/' | ".
        "sed 's/our \$icn = .*/our \$icn = \"$test[$i]{icn}\";/' | " .
        "sed 's/our \$res = .*/our \$res = $test[$i]{res};/' | " .
        "sed 's/our \$tstd = .*/our \$tstd = $test[$i]{tstd};/' " .
        " > 1.txt";
    system $command;
    $command = 
        "sed 's/our \$ndays = .*/our \$ndays = $test[$i]{ndays};/' 1.txt | " .
        "sed 's/our \$delorder = .*/our \$delorder = $test[$i]{delorder};/' | ".
        "sed 's/our \$nuflag = .*/our \$nuflag = \"$test[$i]{nuflag}\";/' | " .
        "sed 's/our \$plev = .*/our \$plev = $test[$i]{plev};/' | " .
        "sed 's/our \$title = .*/our \$title = \"$title\";/' ". 
        " > $title-setup.pl";
    system $command;
    unlink "1.txt";

    # Make the scripts executable
    system "chmod a+x $title-setup.pl";

}


##############################################################################
#
# Build and Run the Grid, Initial Conditions, and the Model
#
##############################################################################

#
# Run the tests for each system
#

for my $i ( 0 .. $#test )
{

    #
    # Run the "One Script" Setup Program
    #
    my $title = "$test[$i]{model}" . "-" . "$test[$i]{icn}";

    # Warn the user
    print "$prefix: Executing modified script '$title-setup.pl' for test ";
    print "$test[$i]{model} $test[$i]{icn}\n";

    # Change to the directory and run it
    chdir "$run_dir";
    my $rc = 0xFFFF & system "perl $title-setup.pl\n";
    $rc = $rc / 256;

    # Interpret the result
    if( $rc == 0 )
    {
        print "$prefix: Script $title-setup.pl returned success\n";
    }
    else
    {
        print "$prefix: Script $title-setup.pl returned code $rc\n";
    }
    print "\n";

}

print <<EOT;
$prefix: Test build and execute phase complete. Use autotest.pl to examine the
results and compare current output to known baselines.

EOT

# That's it, end!
exit 0;


#
# Clean up and leave
#
print "$prefix: done\n";
exit 0;

