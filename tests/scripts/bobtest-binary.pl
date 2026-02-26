#!/usr/bin/perl -w

#
# bobtest-binary.pl
#

#
# BOB Model Test Comparison Script
# Binary Output Comparison
#

#
# This script is used by the ./autotest wrappen to actually examine the output
# of a BOB test run. This test file examines the binary output files.
#

#
# Usage:
#   ./bobtest-binary.pl <baseline-directory> <compare-directory>
#
# Given the baseline directory and the directory containing the current output
# from the last run (usually under the jobs directory), this script determines
# if the output is similar. Each file in the baseline directory is examined.
# 

#
# Normal output possibilities:
#  return 0   PASS              The output matched exactly.
#  return 1   PASS/ACCURACY     The output matched within n digits (see log)
#  return 2   FAIL/ACCURACY
#  return 9   FAIL              The output did not match at all.
# Error condition output possibilities: 
#  return 10  MISSING_ARGUMENTS The command line arguments were missing.
#  return 11  MISSING_BASELINE  The baseline file was not available.
#  return 12  MISSING_LOGFILE   The output file was not available.
#  return 13  CONFIG_MISMATCH   The jobs runs do not match
#  return 99  CRITICAL_ERROR    An unanticipated transient
#

our $prefix = "bobtest-binary";

# Directories
our $baseline_dir;      # Directory containing baseline files
our $compare_dir;       # Directory containing comparision files

# Results
our $result_exactmatch; # Flag for all files matching exactly

# Useful constants
our $output_shell = "tcsh -f -c";
#our $output_redirect = " >& ";


#
# Get and format the parameters
#

# Get the parameters
$baseline_dir = shift;
$compare_dir = shift;

# Make sure the arguments were provided
if( !defined( $baseline_dir ) or !defined( $compare_dir ) or
    $baseline_dir eq "" or $compare_dir eq "" )
{
    print "$prefix: Usage is ./bobtest-binary.pl <baseline-dir> <compare-dir>";
    print "\n";
    exit 10; # MISSING ARGUMENTS
}

# Remove trailing slashes
($baseline_dir =~ s/\/$// );
($compare_dir =~ s/\/$// );

# Print the welcome message
print "$prefix: BOB Model Binary File Testing\n";
print " Baselines in: $baseline_dir\n";
print " Comparing in: $compare_dir\n";

#
# Confirm that the directories exist
#
if( !-e( $baseline_dir) or !-d( $baseline_dir ))
{
    print "$prefix: Baseline directory $baseline_dir does not exist\n";
    exit 11; # MISSING_BASELINE
}
if( !-e( $compare_dir) or !-d( $compare_dir ))
{
    print "$prefix: Comparison directory $compare_dir does not exist\n";
    exit 12; # MISSING_LOGFILE
}

# Based on the directory names, extract the job names
(my $baseline_job) = ($baseline_dir =~ m/.*\/(.*)$/ );
(my $compare_job) = ($compare_dir =~ m/.*\/(.*)$/ );

# Remove the architecture designation from the baseline
($baseline_job =~ s/.Darwin// );
($baseline_job =~ s/.AIX// );

# Make sure that they're not pulling a fast one on us with different jobs
if( $baseline_job ne $compare_job )
{
    print "Baseline job title: $baseline_job\n";
    print "Comparison job title: $compare_job\n";
    print "$prefix: Job names for baseline and current comparison run ";
    print "do not match\n";
    exit 13; # CONFIG_MISMATCH
}
print " Job title:    $baseline_job\n";

# 
# Get the filelist
#
if( !opendir( DIR, $baseline_dir ))
{
    print "$prefix: Could not open directory $baseline_dir\n";
    exit 99;
}

# We used to look for just number files, but now use any real file
#our @files = grep { /.*\.\d\d\d\d/ and -f "$baseline_dir/$_" } readdir( DIR );
our @files = grep { -f "$baseline_dir/$_" } readdir( DIR );
closedir DIR;
print " File count:   $#files\n";

#
# Perform the comparision
#

# Make sure that we are actually comparing some files
if( $#files == -1 )
{
    print "$prefix: The baseline directory contains no files\n";
    print "$prefix: There is no baseline for this test case\n";
    exit 11; # MISSING_BASELINE
}

# Presume that all files match exactly
$result_exactmatch = 1;

# Examine every file
foreach my $file ( @files )
{
    # Generate the file names
    my $baseline_file = $baseline_dir . "/" . $file;
    my $compare_file = $compare_dir . "/" . $file;

    # Make sure the comparison file exists
    if( !-e( $compare_file ))
    {
        print "$prefix: Error while processing file $file\n";
        print "$prefix: The comparison log file could not be found\n";
        exit 12; # MISSING_LOGFILE
    }

    # Determine if the files match exactly
    my $result = 0xffff & system "$output_shell \"" .
        "cmp -s $baseline_file $compare_file\"";
    $result = $result / 256;

    # If the files don't match, record the error
    if( $result != 0 )
    {
        $result_exactmatch = 0;
        print "$prefix: File $file does not match exactly\n";
        exit 9; # FAIL
    }

}

print "$prefix: Files match exactly\n";
exit 0; # PASS

