#!/usr/bin/perl -w

#
# BOB Model System Build and Run Script
#
# This script provides an interactive method for building and executing the BOB
# model on several architectures, including Darwin, AIX, and Linux. This script
# supercedes the 'rungrid', 'runic', and 'runbob' shell scripts.
#

#
# THIS IS THE ** SHALLOW WATER TEST CASE ** VERSION OF THE SETUP SCRIPT
#

# Standard Perl includes
use strict;
use IO::File;

# Get the architecure
our $arch = `uname -s`;
chomp( $arch );

##############################################################################
#
# Configuration Section
#
##############################################################################

# Run interactive? When we do automated testing, we use a very bad BOB trick:
# we use sed to edit the declarations in this section! By changing
# $interactive, we can skip the user prompts.
our $interactive = 1;       # Prompts user for data if True

#
# Default execution parameters
#
our $label = "test1";       # Job identifier
our $icn = "bti";           # Type of initial condition
our $res = 85;              # Spectral resolution
our $tstd = 2880;           # Number of time steps per day
our $ndays = 10;            # Length to run in days
our $ntst;                  # ... Derived number of timesteps
our $ndump;                 # ... Derived daily output interval
our $delorder = 2;          # Order of hyperdiffusion 2/4/6/8
our $nu;                    # ... Configured from delorder
our $nuflag = "FIXNU";      # Order of hyperdiffusion 
our $restart = 0;           # Flag to restart from file
our $plev = 1;              # Number of uncoupled levels
our $plon;                  # ... Configured from res

#
# Parallelization Parameters
#
our $nnodes;                # Number of nodes
our $nppn;                  # Number of processors per node
our $mpi;                   # Use MPI
our $nptotal;               # Total number of processors

# Platform-specific parallelization
if( $arch eq "Darwin" )
{
    $nnodes = 1;
    $nppn = 1;
    $mpi = 0;
}
elsif( $arch eq "AIX" )
{
    $nnodes = 1;            # One node only, please, Vasily 
    $nppn = 8;              # On bluesky, we have EIGHT! EIGHT! np/node
    $mpi = 1;
}
elsif( $arch eq "Linux" )
{
    $nnodes = 4;
    $nppn = 2;
    $mpi = 1;
}

##############################################################################
#
# Execution Section
#
##############################################################################

# Naming prefixes
our $prefix = "setup";              # Prefix 
our $title = "setup";               # Title for output lines

#
# Detect the model automatically
#
our $model = "";            # Which model are we? swbob / pebob
our $cur_dir = `pwd`; chomp( $cur_dir );
if( $cur_dir =~ m/\/swbob/ ) { $model = "swbob"; }
elsif( $cur_dir =~ m/\/pebob/ ) { $model = "pebob"; }
else
{
    print "$prefix: Cannot determine model from directory $cur_dir\n";
    exit 1;
}
if( $model ne "swbob" )
{
    print "$prefix: The setup files are mixed up. This is the swtc\n";
    print "version of the setup file, and you're running in the\n";
    print "primitive equations version of the model.\n";
    exit 1;
}

# Prototypes
sub parameterprompt( $$$$ );
sub changedir( $ );
sub RunExecutable( $$$ );
sub RunLoadLevelerJob( $$ );

# Directories
our $dir_current;                   # Current directory
our $dir_root;                      # Root BOB directory

# Other configuration data
our $config_make;                   # Make executable

# Temporary variables that are useful
my $source;
my $dest;
my $command;
my $result;

# ------------------------------------------------------------
# Interactive Configuration
# ------------------------------------------------------------

print "$prefix: BOB configuration and execution setup script\n";

if( $interactive )
{

    print "\n";
    print "Please edit or confirm the execution configuration.\n";
    print "  * To accept a default value, press Enter.\n";
    print "  * To see a list of acceptable values, enter ? and press Enter.\n";
    print "\n";

    #$label = parameterprompt( "label", $label, "a simple job identifier", "" );
    $icn = parameterprompt( "icn", $icn, 
        "the type of initial condition", "bti");
    $res = parameterprompt( "res", $res, 
        "the spectral resolution", "42,85,170,341" );
    $tstd = parameterprompt( "tstd", $tstd, "the number of time steps per day", 
        "144,288,576" );
    $ndays = parameterprompt( "ndays", $ndays, 
        "the length of run in days", "" );
    $delorder = parameterprompt( "delorder", $delorder, 
        "the order of hyperdiffusion", "2,4,6,8" );
    $nuflag = parameterprompt( "nuflag", $nuflag, 
        "the order of hyperdiffusion", "FIXNU,VARNU" );
    #$restart = parameterprompt( "restart", $restart, 
    #    "flag to restart from file", "0,1" );
    $plev = parameterprompt( "plev", $plev, 
        "the number of levels", "" );

    if( $arch eq "AIX" or $arch eq "Linux" )
    {
        print "\n";
        print "Please confirm or edit the parallelization configuration:\n";
        $nnodes = parameterprompt( "nnodes", $nnodes, 
            "the number of nodes", "" );
        $nppn = parameterprompt( "nppn", $nppn, 
            "the number of processors per node", "1,2,4,8,16,32" );
    }
}

#
# Select dependent values based on user selections
#
if( $res == 2730 ) { $plon=8192; }
elsif( $res == 1365 ) { $plon=4096; }
elsif( $res == 682 )  { $plon=2048; }
elsif( $res == 341 )  { $plon=1024; }
elsif( $res == 170 )  { $plon=512; }
elsif( $res == 85 )   { $plon=256; }
elsif( $res == 42 )   { $plon=128; }
elsif( $res == 21 )   { $plon=64; }
else
{
    print "$prefix: Error - resolution $res is invalid\n";
    exit 1;
}

# Configure delorder
if( $model eq "swbob" )
{
    # Set the delorder for shallow water equations *** in m^delorder/s ***
    if ( $delorder == 2 ) { $nu="1.0D5"; }
    elsif ( $delorder == 4 ) { $nu="2.0D5"; }
    elsif ( $delorder == 8 ) { $nu="4.0D5"; }
    else
    {
        print "$prefix: Error -- DELORDER $delorder is invalid\n";
        exit 1;
    }
}
elsif( $model eq "pebob" )
{
    # Set the delorder for primitive equations *** in RADIUS^delorder/s ***
    if( $delorder == 2 ) { $nu = "1.231841395197D-8"; }
    elsif( $delorder == 4 ) { $nu = "1.517433222D-11"; }
    elsif( $delorder == 8 ) { $nu = 0; $nuflag="VARNU"; }
    else
    {
        print "$prefix: Error -- DELORDER $delorder is invalid\n";
        exit 1;
    }
}
else
{
    print "$prefix: Error -- model '$model' is invalid\n";
    exit 1;
}


# Configure the total number of timesteps
$ntst = $ndays * $tstd;
$ndump = $tstd / 24;

# Derived parallelization
$nptotal = $nnodes * $nppn;
print "$prefix: Using $nnodes nodes x $nppn tasks / node = $nptotal tasks\n";

# ------------------------------------------------------------
# Get the Architecture and derive the directories
# ------------------------------------------------------------

#
# Get the architecture
#
if( $arch eq "Darwin" )
{
    $config_make = "gnumake";
}
elsif ($arch eq "AIX" )
{
    $config_make = "gmake";
}
else
{
    print "$prefix: Architecture '$arch' is not supported\n";
    exit 1;
}

#
# Get the directory
#
$dir_current = `pwd`;
chomp( $dir_current );

# Derive the root directory
$dir_root = $dir_current;
$dir_root =~ s/\/run//;

print "\n";

# ------------------------------------------------------------
# Step 1 of 3: Build the grids
# ------------------------------------------------------------

print "$prefix: Preparing to generate the grid...\n";
# If the grid already exists, skip this step
if(  -e $dir_root . "/grids/GRID.T$res" )
{
    print "$prefix: Found $dir_root/grids/GRID.T$res\n";
    print "$prefix: Grid GRID.T$res already exists, skipping\n";
    print "$prefix> ";
    printf "%-50s", $title . " Grid T$res Generation";
    print "SKIPPED\n";
}
else
{
    #
    # Adjust the source code compilation constants
    #
    print "$prefix: Building code for generating the grid\n";
    $source = $dir_root . "/src/include/params.h.temp";
    $dest = $dir_root . "/src/include/params.h";
    $command = "sed 's/XNPES/1/' $source | ".
               "sed 's/XPLON/$plon/' | " . 
               "sed 's/XPLEV/1/' > $dest";
    system $command;

    #
    # Create the grid directory and the grid build directory
    #
    if( !(-e $dir_root . "/grids" ))
    {
        mkdir( $dir_root . "/grids" ) 
            or die "$prefix: Could not create directory $dir_root/grids\n";
    }
    if( !(  -e $dir_root . "/build_grid" ))
    {
        mkdir( $dir_root . "/build_grid" ) 
            or die "$prefix: Could not create directory $dir_root/build_grid\n";
    }

    #
    # Build the grid executable
    #
    changedir "$dir_root/build_grid";
    system "cp $dir_root/src/grid/Makefile .";
    print "$prefix: Building grid executable now (gridx)\n";
    if( !RunExecutable $config_make, "$dir_root/run/$title-grid-compile.log", 
        $title . " Grid T$res Compilation (gridx)" ) { exit 1; }
    system "cp gridx $dir_root/grids/gridx.T$res";

    #
    # Run the grid executable. 
    #
    changedir "$dir_root/grids";
    print "$prefix: Running grid execuable now (gridx)\n";
    if( !RunExecutable "./gridx.T$res", "$dir_root/run/$title-grid-run.log", 
        $title . " Grid T$res Execution (gridx)" ) { exit 1; }

    # Delete the build directory and the executable
    system "rm -rf $dir_root/build_grid";
    system "rm -f gridx.T$res";

}

print "\n";


# ------------------------------------------------------------
# Step 2 of 3: Build the initial conditions
# ------------------------------------------------------------

print "$prefix: Preparing to generate the initial conditions...\n";

# Create the job name and run directoy
our $ic_name;
our $ic_inifilename;
if( $model eq "swbob" ) 
{ 
    $ic_name  = "$label.$icn.T$res.ic";
    $ic_inifilename = "$icn.T$res.ic";
}
else 
{ 
    $ic_name = "$label.$icn.T$res" . "L$plev.ic";
    $ic_inifilename = "$icn.T$res" . "L$plev.ini";
}
our $ic_dir = $dir_root . "/jobs/" . $ic_name;

# If the ic job directory already exists, skip this step
if( -e "$dir_root/ics/$ic_inifilename" )
{
    print "$prefix: Found $dir_root/ics/$ic_inifilename\n";
    print "$prefix: Job output ics/$ic_inifilename\n";
    print "already exists, skipping\n";
    print "$prefix> ";
    printf "%-50s", $title . " Initial Condition Generation";
    print "SKIPPED\n";
}
else
{
    #
    # Adjust the source code compilation constants
    #
    print "$prefix: Building code for initial conditions $ic_name\n";
    $source = $dir_root . "/src/include/params.h.temp";
    $dest = $dir_root . "/src/include/params.h";
    $command = "sed 's/XNPES/$nptotal/' $source | ".
               "sed 's/XPLON/$plon/' | " . 
               "sed 's/XPLEV/$plev/' > $dest";
    system $command;

    #
    # Create the build directory and then the jobs and job ic directories
    #
    if( !(  -e $dir_root . "/build_icn" ))
    {
        mkdir( $dir_root . "/build_icn" ) 
            or die "$prefix: Could not create directory $dir_root/build_icn\n";
    }
    if( !(-e $dir_root . "/jobs" ))
    {
        mkdir( $dir_root . "/jobs" ) 
            or die "$prefix: Could not create directory $dir_root/jobs\n";
    }
    if( !(-e $dir_root . "/ics" ))
    {
        mkdir( $dir_root . "/ics" ) 
            or die "$prefix: Could not create directory $dir_root/ics\n";
    }
    if( !(-e $ic_dir ))
    {
        mkdir( $ic_dir ) 
            or die "$prefix: Could not create directory $ic_dir\n";
    }

    #
    # Build the icn executable
    #
    changedir "$dir_root/build_icn";
    system "rm -rf *.o";
    system "cp $dir_root/src/genini/$icn/Makefile .";
    print "$prefix: Building initial condition executable now (genx)\n";
    if( !RunExecutable "$config_make _MPI=$mpi", 
        "$dir_root/run/$title-ic-compile.log", 
        $title . " Initial Condition Compilation (genx)" ) { exit 1; }

    # Copy the grid and the executable to the ic run directory
    changedir "$ic_dir";
    if( (0xffff & system "cp $dir_root/grids/GRID.T$res .") != 0 )
    {
        print "$prefix: Could not copy grids/GRID.T$res to jobs directory\n";
        exit 1;
    }
    if( (0xffff & system "cp $dir_root/build_icn/genx .") != 0 )
    {
        print "$prefix: Could not copy genx to jobs directory\n";
        exit 1;
    }

    #
    # Run the icn executable
    #
    print "$prefix: Preparing to run initial condition executable (genx)\n";

    if( $arch eq "Darwin" )
    {
        #
        # We're on Darwin, so run the executable directly
        #
        changedir "$ic_dir";
        print "$prefix: Running initial condition execuable now (genx)\n";
        if( !RunExecutable "./genx", 
            "$dir_root/run/$title-ic-run.log", 
            $title . " Initial Condition Execution (genx)" ) { exit 1; }

        # Delete the build directory and the executable
        system "rm -rf $dir_root/build_icn";
        if(( 0xffff & 
              system "mv $ic_dir/progsc.ini $dir_root/ics/$ic_inifilename")!=0)
        {
            print "$prefix: Couldn't copy initial condition output " .
                  "$ic_dir/progsc.ini to\n" .
                  "target directory $dir_root/ics/$ic_inifilename\n";
            exit 1;
        }
    }
    elsif( $arch eq "AIX" )
    {
        #
        # We're on AIX, so use LoadLeveler
        #

        # Open the output file
        my $fp = new IO::File "$ic_dir/bob_genx.lls", "w";
        if( !defined $fp )
        {
            die "$prefix: Could not open output file bob_genx.lls\n";
        }

        #
        # Write the LLS script
        #
        print $fp <<EOT;
#!/bin/csh
#
# LoadLeveler batch commands that are used if this script is submitted to
#   the share batch queue:
#
#\@job_name         = bob_genx 
#\@wall_clock_limit = 00:00:30
#\@output=out
#\@error=err
#\@job_type=parallel
#\@node=$nnodes
#\@total_tasks=$nptotal
#\@network.MPI=csss,not_shared,us
#\@node_usage=not_shared
#\@class=all_sp8

#\@notification=error

#\@queue

setenv MP_SHARED_MEMORY yes

$ic_dir/genx > $dir_root/run/$title-ic-run.log
mv $ic_dir/progsc.ini $dir_root/ics/$ic_inifilename

EOT

        # Close the file
        $fp->close;

        #
        # Submit to Loadleveler
        #
        print "$prefix: Submitting initial condition job to LoadLeveler\n";
        changedir $ic_dir;
        RunLoadLevelerJob( "bob_genx.lls" ,
            $title . " Initial Condition Execution (genx)" );
    }
    else
    {
        print "$prefix: Architecture $arch is not supported\n";
        exit 1;
    }

} # Step 2 (ic)

print "\n";

# ------------------------------------------------------------
# Step 3 of 3: Build the model
# ------------------------------------------------------------

print "$prefix: Preparing to generate the BOB model...\n";

# Create the job name and run directoy
our $model_name = "$label.$icn.T$res";
our $model_dir = $dir_root . "/jobs/" . $model_name;

# We NEVER skip this step. We always want to run the model. 
{
    #
    # Adjust the source code compilation constants
    #
    print "$prefix: Building code for BOB model run\n";

    # Adjust the parameters
    $source = $dir_root . "/src/include/params.h.temp";
    $dest = $dir_root . "/src/include/params.h";
    $command = "sed 's/XNPES/$nptotal/' $source | ".
               "sed 's/XPLON/$plon/' | " . 
               "sed 's/XPLEV/$plev/' > $dest";
    system $command;

    # Adjust the delorder
    $source = $dir_root . "/src/model/hyper.h.temp";
    $dest = $dir_root . "/src/model/hyper.h";
    $command = "sed 's/XNU/$nu/' $source > $dest";

    # Update the environment
    $ENV{ 'DELORDER' } = "DEL$delorder";
    $ENV{ 'NU' } = "$nuflag";
    $ENV{ 'CASE' } = "\U$icn";

    #
    # Create the build directory and then the jobs directory
    #
    if( !(  -e $dir_root . "/build_bob" ))
    {
        mkdir( $dir_root . "/build_bob" ) 
            or die "$prefix: Could not create directory $dir_root/build_bob\n";
    }
    if( !(-e $model_dir ))
    {
        mkdir( $model_dir ) 
            or die "$prefix: Could not create directory $model_dir\n";
    }

    #
    # Build the icn executable
    #
    changedir "$dir_root/build_bob";
    system "rm -rf *.o";
    system "cp $dir_root/src/model/Makefile .";
    print "$prefix: Building model executable now (bobx)\n";
    if( !RunExecutable "$config_make _MPI=$mpi", 
        "$dir_root/run/$title-bob-compile.log", 
        $title . " Model Compilation (bobx)" ) { exit 1; }

    # Copy the grid and the executable to the ic run directory
    changedir $model_dir;
    if( (0xffff & system "cp $dir_root/build_bob/bobx .") != 0 )
    {
        print "$prefix: Could not copy bobx to job run directory\n";
        exit 1;
    }
    if( (0xffff & system "cp $dir_root/grids/GRID.T$res .") != 0 )
    {
        print "$prefix: Could not copy grids/GRID.T$res to job run directory\n";
        exit 1;
    }

    # Select the appropriate input file
    my $infile;
    if( $restart )
    {
        $infile = "restartfile.ini";
    }
    else
    {
        $infile = $ic_inifilename;
        if( (0xffff & system "cp $dir_root/ics/$infile .") != 0 )
        {
            print "$prefix: Could not copy ic file $infile ";
            print "to job run directory\n";
            exit 1;
        }
    }

    #
    # Write the input namelist
    #

    # Open the output file
    my $fp = new IO::File "$model_dir/bobx.in", "w";
    if( !defined $fp )
    {
        die "$prefix: Could not open output file bobx.nl\n";
    }

    # Write the contents
    print $fp <<EOT;
&MODELNL
CTITLE    = '$model_name'
CASEID    = '$model_name'
NSPDAY    = $tstd
NTIMESTEP = $ntst
INIFILE   = './$infile'
RSTFREQ   = -1
ZAVGFREQ = $ndump
/
EOT
    $fp->close;

    #
    # Execute the model
    #
    print "$prefix: Preparing to run model (bobx)\n";

    if( $arch eq "Darwin" )
    {
        #
        # We're on Darwin, so run the executable directly
        #
        changedir "$model_dir";
        print "$prefix: Running model execuable now (bobx)\n";
        if( !RunExecutable "./bobx < bobx.in", 
            "$model_dir/bobx.out", 
            $title . " Model Execution (bobx)" ) { exit 1; }

        # Delete the build directory and the executable
        system "rm -rf $dir_root/build_bob";

    }
    elsif( $arch eq "AIX" )
    {
        #
        # We're on AIX, so submit the job to LoadLeveler
        #

        # Open the output file
        my $fp = new IO::File "$model_dir/bobx.lls", "w";
        if( !defined $fp )
        {
            die "$prefix: Could not open output file bob_bobx.lls\n";
        }

        #
        # Write the LLS script
        #
        print $fp <<EOT;
#!/bin/csh
#
# LoadLeveler batch commands that are used if this script is submitted to
#   the share batch queue:
#
#\@job_name         = swbobx 
#\@wall_clock_limit = 00:10:00
#\@output=out
#\@error=err
#\@job_type=parallel
#\@node=$nnodes
#\@total_tasks=$nptotal
#\@network.MPI=csss,not_shared,us
#\@node_usage=not_shared
#\@class=all_sp8

#\@notification=error

#\@queue

setenv MP_SHARED_MEMORY yes

$model_dir/bobx < bobx.in > $model_dir/bobx.out

EOT

        # Close the file
        $fp->close;

        #
        # Submit to Loadleveler
        #
        print "$prefix: Submitting model job to LoadLeveler\n";
        changedir $model_dir;
        RunLoadLevelerJob( "bobx.lls" ,
            $title . " Model Execution (bobx)" );

    }
    else
    {
        print "$prefix: Architecture $arch is not supported\n";
        exit 1;
    }

} # Step 3 (model)
print "\n";

# ------------------------------------------------------------
# Clean up and leave
# ------------------------------------------------------------

# Print an angle bracket output line to force a CRLF in the output
# e-mail. Otherwise, they all munge together and it's hard to read
print "$prefix> \n";
print "$prefix: Done\n";

# Script ends here
exit;

##############################################################################
#
# Support Subroutines
#
##############################################################################

#
# parameterprompt
#
sub parameterprompt( $$$$ )
{

    #
    # This procedure is used to query the user for an execution parameter.
    # 

    # Get the arguments 
    my $name = shift(@_);           # Short name of parameter
    my $default = shift(@_);        # Default value
    my $description = shift(@_);    # Brief description
    my $validtext = shift(@_);      # CSV of permitted valid values

    # Convert the CSV valid list into a real list
    my @validlist;
    @validlist = split( ',', $validtext );

    my $temp = "";

    #
    # Prompt the user until they get it right!
    #
    while(1)
    {

        # Provide the default prompt
        print "    $name ($default)? ";
        $temp = <STDIN>;
        chomp( $temp );

        # If no change was requested, then break here
        if( $temp eq "" )
        {
            $temp = $default;
            last;
        }

        # Otherwise, make sure it matches
        my $valid = 0;
        if ($#validlist == -1 )
        {
            # There are no choices, so this is freeform
            last;
        }
        else
        {
            # Make sure the choice matches a valid selection
            foreach my $count ( 0 .. $#validlist )
            {
                if( $validlist[$count] eq $temp )
                 {
                     $valid = 1;
                     last;
                 }
            }
            if( $valid )
            {
                last;
            }
        }

        # If the entry is valid, we're done
        if( $valid )
        {
            last;
        }

        # Print a helpful message
        print "        Sorry, that entry wasn't valid.\n";
        print "        Valid values for $description are:\n";
        print "          " . join( ', ', @validlist ) . "\n";

    }

    # Return the new value to the caller
    return $temp;

}

#
# changedir
#
sub changedir( $ )
{

    # 
    # This subroutine changes to the specified directory. If the 
    # directory does not exist, then a pleasant errr message is displayed and
    # the program terminated with an error code.
    #

    my $dir = shift;
    
    if( !chdir $dir )
    {
        print "$prefix: Could not change to directory '$dir'\n";
        print "$prefix: Terminating\n";
        exit 1;
    }

}

#
# RunExecutable
#
sub RunExecutable( $$$ )
{
    #
    # This procedure runs an executable, saving the output and printing a
    # disposition.
    #

    # Parameters
    my $command = shift;            # Executable command to run
    my $outputfile = shift;         # File to save output
    my $linetitle = shift;          # Name of title for output line

    my $final_result;

    # Make up a command line
    my $commandline = "tcsh -f -c \"" . 
        "(/usr/bin/time -p $command ) >& $outputfile\"";

    # Run the command
    my $rc = 0xffff & system "$commandline";
    $rc = $rc / 256;

    #
    # Make a quick scan through the output looking for forbidden keywords, like
    # the infamous BOB "Stopped:" error message, which is bad.
    #
    my $texterror = 0;

    # Open the log file
    my $logfp = new IO::File "$outputfile", "r";
    if( !defined $logfp )
    {
        print "$prefix: Could not open output log file $outputfile\n";
        exit;
    }

    # Look for forbidden keywords
    while( <$logfp> )
    {
        if( m/Stopped:/ )
        {
            $texterror = 1;
        }
    }
    $logfp->close;

    #
    # Interpret the result
    #
    if( $rc == 0 and $texterror == 0 )
    {
        print "$prefix: Command $command returned success\n";
    }
    else
    {
        print "$prefix: Command $command returned $rc (problem detected)\n\n";
        print "For errors, please see the log file:\n";
        print "$outputfile\n";

        print "------------------------------------";
        print "------------------------------------\n";
        print "$commandline\n";
        print "------------------------------------";
        print "------------------------------------\n";
        system "tail -12 $outputfile";
        print "------------------------------------";
        print "------------------------------------\n\n";
    }

    # Print the disposition
    print "$prefix> ";
    printf "%-50s", $linetitle;
    if( $rc == 0 and $texterror == 0 )
    {
        print "EXECUTED";
        $final_result = 1;
    }
    else
    {
        print "PROBLEM DETECTED";
        $final_result = 0;
    }
    print "\n";

    return $final_result;

}

#
# RunLoadLevelerJob
#
sub RunLoadLevelerJob( $$ )
{

    #
    # This procedure runs a loadleveler job and blocks until the job completes.
    # This is useful for this test system because we can't run the model until
    # the grid job has completed. Similarly, we can't test until the run
    # finishes.
    #

    my $jobscript = shift;      # LLS Script File
    my $linetitle = shift;      # Title for output disposition
    my $jobid;                  # Job ID returned from supercomputer
    my $i;                      # Iterator


    #
    # Submit the job and get the text
    #
    print "$prefix: Submitting batch job $jobscript\n";
    print "-----------\n";
    my $result = `tcsh -f -c 'llsubmit $jobscript'`;
    print "-----------\n";
    chomp $result;

    # Parse for the job name
    ($jobid) = ( $result =~
        m/submit: The job "(.*)" has been submitted./ );
    if( !defined( $jobid ))
    {
        print "$prefix: Job name could not be extracted\n";

        # Print the disposition
        print "$prefix> ";
        printf "%-50s", $linetitle;
        print "PROBLEM DETECTED";
        print "\n";
        exit 1;
    }
    print "$prefix: Job recognized as $jobid, waiting for completion...\n";

    #
    # Loop while there are jobs running
    #
    my $jobs = 1;
    my $starttime = time();
    while( $jobs )
    {
    
        # Get the number of lines returned by the LoadLeveler Query
        my $lines = `llq $jobid | wc -l`;

        if( $lines == 1 )
        {
            $jobs = 0;
        } 
        else
        {   
            # Wait 30 seconds and try again
            my $currenttime = time();
            my $elapsedtime = $currenttime - $starttime;
            print "   ... Waited $elapsedtime seconds, ";
            print "still waiting...\n";
            sleep 30;
        }   
    }       
            
    # Print the wait time results
    my $currenttime = time();
    my $elapsedtime = $currenttime - $starttime;
    print "$prefix: Waited $elapsedtime seconds for job to complete\n";

    # Print the disposition
    print "$prefix> ";
    printf "%-50s", $linetitle;
    print "$jobid";
    print "\n";

}

