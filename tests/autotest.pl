#!/usr/bin/perl -w
use strict;

#
# autotest.pl
# BOB Automated Testing System
#

# ** Works for both SWBOB and PEBOB without modification **

require IO::File;
use TestCases;

##############################################################################
#
# Test Environment Generation Section
#
##############################################################################

# Runtime globals
our $prefix = "autotest";   # Prefix for autobuild output
our $arch;                  # Architecture 
our $cur_dir;               # Current directory: ../__bob/tests
our $base_dir;              # Base directory:    ../__bob
our $jobs_dir;              # Jobs directory:     ../__bob/jobs
our $baseline_dir;          # Baseline directory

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
$jobs_dir = $base_dir . "/jobs";
$jobs_dir =~ s/\/\//\//;

$baseline_dir = $base_dir . "/tests/baselines";
$baseline_dir =~ s/\/\//\//;

##############################################################################
#
# Examine this test case
#
##############################################################################

#
# Run the tests for each system
#

my $count_pass = 0;
my $count_condpass = 0;
my $count_condfail = 0;
my $count_fail = 0;
my $count_skipped = 0;
my $count_errors = 0;

for my $i ( 0 .. $#test )
{

    #
    # Run the "One Script" Setup Program
    #
    my $title = "$test[$i]{model}" . "-" . "$test[$i]{icn}";

    #
    # IMPORTANT: We need to determine the job name so we can find it
    # in the jobs directory and the baselines directory. The following three
    # lines are copied from /run/setup.pl, the One Script. If you change that
    # script, you need to change this too!
    #

    # Create the job name and run directoy
    my $model_name = "$test[$i]{label}.$test[$i]{icn}.T$test[$i]{res}";

    # Now, derive the real job and baseline directories
    my $test_jobs_dir = $jobs_dir . "/$model_name";
    my $test_baseline_dir = $baseline_dir . "/$model_name.$arch";

    # Warn the user
    print "$prefix: Executing bobtest-binary for test ";
    print "$test[$i]{model} $test[$i]{icn}\n";

    #
    # Run the test now
    # 

    # If the output temp file exists, delete it
    if( -e( "_output.tmp" ))
    {
        system "rm -f _output.tmp";
    }

    # Run the test
    my $commandline = "tcsh -f -c \"" .
        "scripts/bobtest-binary.pl $test_baseline_dir $test_jobs_dir ". 
        ">& _output.tmp\"";
    my $rc = (0xffff & system $commandline) / 256;

    # Print the disposition
    print "autotest> ";
    printf "%-45s", "$model_name $test[$i]{ndays}" . "-day " . 
           "$test[$i]{tstd}-tstd";
        
    if( $rc==0 )    { print "PASS"; $count_pass++ }
    elsif( $rc==1 ) { print "PASS / CHECK ACCURACY"; $count_condpass++; }
    elsif( $rc==2 ) { print "FAIL / CHECK ACCURACY"; $count_condfail++}
    elsif( $rc==9 ) { print "FAIL ******"; $count_fail++ }
    elsif( $rc==11 ) { print "SKIPPED / NO BASELINE"; $count_skipped++; }
    elsif( $rc==12 ) { print "SKIPPED / NO LOGFILE"; $count_skipped++; }
    elsif( $rc==13 ) { print "SKIPPED / NAMELIST"; $count_skipped++; }
    else            { print "INTERNAL ERROR"; $count_errors++; }
    print "\n";

    # If the disposition was failure, print the end of the output.
    if( $rc != 0 )
    {

        print "------------------------------------";
        print "------------------------------------\n";
        system "tail -16 _output.tmp";
        print "------------------------------------";
        print "------------------------------------\n\n";

    }

    # Remove the temporary file
    system "rm -f _output.tmp";

}

#
# Clean up and leave
#
print "$prefix: done\n";
exit 0;

