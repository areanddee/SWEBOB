#!/usr/bin/perl -w

#
# BOB System Test Framework
#
# This integrated testing engine connects to the remote machines and runs the
# test suite. The test suite framework must be installed on all of the remote
# machines before this will work. 
#

# Standard Perl includes
use strict;
use IO::File;
use Net::SMTP;
use MIME::Lite;

sub get_currentime;
sub get_timeprefix;

chdir "/Users/matthew/nightly-tests";

##############################################################################
#
# Testing Configuration 
#
##############################################################################

#
# Configure the e-mail addresses and server
#
my $email_from = "mattheww\@scd.ucar.edu";
MIME::Lite->send( 'smtp', "niwot.scd.ucar.edu", Timeout=>60 );

#
# Destination e-mail addresses: Hash with attributes
#   address=>'address'
#   format=>'html' or format=>'text'
#
my @email_to = ( { address=>'mattheww@scd.ucar.edu', format=>"html" } );

#my @email_to = (
#    { address=>'mattheww@scd.ucar.edu', format=>"html" },
#    { address=>'dennis@scd.ucar.edu', format=>"html" }, 
#    { address=>'loft@scd.ucar.edu', format=>"html" } );

#
# Testing Architectures
#

# Darwin
my $test_darwin = {
    name => "Darwin (localhost)", 
    batch => 0,

    phase1command => "/bin/tcsh -c \"" .
        "cd /Users/matthew/nightly-tests/local;" . "
        ./testbob-local-phase1.pl\"",
    phase1log => "Darwin-build",

    phase2command => "/bin/tcsh -c \"" .
        "cd /Users/matthew/nightly-tests/local;." . 
        "/testbob-local-phase2.pl\"",
    phase2log => "Darwin-test" };

# AIX
my $test_aix = {
    name => "AIX (bluesky)",
    batch => 1, 

    phase1command => "ssh mattheww\@bluesky.ucar.edu ".
        "'/usr/local/bin/tcsh -c \"" .
        "cd /ptmp/mattheww/nightly-tests/local;" .
        "./testbob-local-phase1.pl\"'",
    phase1log =>"AIX-build", 

    phase2command => "ssh mattheww\@bluesky.ucar.edu ".
        "'/usr/local/bin/tcsh -c \"" .
        "cd /ptmp/mattheww/nightly-tests/local;" .
        "./testbob-local-phase2.pl\"'",
    phase2log => "AIX-test" };

# Select which test platforms to test here
#our @system = ( $test_sunos, $test_darwin, $test_aix );
our @system = ( $test_darwin, $test_aix );

##############################################################################
#
# This is where the program starts
#
##############################################################################

# Processing variables
my $i;      # Test system iterator

# Execution prefixes
our $prefix = "integrated-test";

# File and directory prefixes
our $file_prefix = get_timeprefix();
our $dirname = $file_prefix;
$file_prefix = $file_prefix . "-bob-";

# Local processing variables 
my $output;         # Output from execution
my $logfile;        # Where to store the output
my $logfp;
my $rc;

# PID Tracking
my @pidlist;            # List of child PIDs

#
# Run each test case in parallel using fork
#
for $i ( 0 .. $#system )
{

    # Fork a new child process
    my $pid = fork();
    die "$prefix: Fork failed: $!\n" unless defined $pid;

    # 
    # Split parent/child actions
    #
    if( $pid )
    {

        # The parent process needs to keep track of the child PIDs
        print "$prefix: Forked process $i for $system[$i]{name}\n";
        push @pidlist, $pid;

    }
    # -----------------------------------------------------------------------
    # Parallel (child) forked section
    else
    {

        #
        # This is the parallel child code!
        #

        # Phase 1: Checkout and build the software
        print "$prefix-$$: Running phase 1 on ";
        print "$system[$i]{name}...\n";
        $logfile = "$file_prefix" . "$system[$i]{phase1log}.txt";
        $rc = 0xffff & system "$system[$i]{phase1command} >& $logfile";
        system "echo \"$logfile\" >> $logfile";

        # Phase 2: Run the autotest script
        print "$prefix-$$: Running phase 2 on ";
        print "$system[$i]{name}...\n";
        $logfile = "$file_prefix" . "$system[$i]{phase2log}.txt";
        $rc = 0xffff & system "$system[$i]{phase2command} >& $logfile";
        system "echo \"$logfile\" >> $logfile";

        # Terminate the child process
        print "$prefix-$$: done\n";
        exit( 0 );

    }
    # -----------------------------------------------------------------------
}

#
# Now, wait for all of the PIDs to terminate
#
foreach my $pid ( @pidlist )
{
    waitpid( $pid, 0 );
}

##############################################################################
#
# Sequential part: output collation and e-mail generation
#
##############################################################################

# Output variables
our $output_email;

#
# Start the output e-mail
#
$output_email = "BOB Automated Testing Report" . "\n" . 
    get_currenttime() . "\n\n";

#
# Cycle through each testing system, issuing the appropriate commands
# 
for $i ( 0 .. $#system )
{

    # Write the section header
    $output_email = $output_email . 
        "-------------------------------------------------" .
        "-----------------------------\n" .
        "Results from $system[$i]{name}\n\n";


    # Open the first phase log file
    print "$prefix: Collecting data from phase 1 on ";
    print "$system[$i]{name}...\n";
    $logfile = "$file_prefix" . "$system[$i]{phase1log}.txt";
    $logfp = new IO::File "$logfile", "r";
    if( !defined $logfp )
    {
        print "$prefix: Could not open log file\n";
        $output_email = $output_email . 
            "$prefix: Could not open log file $logfile\n";
        next;
    }

    # Read the data
    $output = "";
    while( <$logfp> )
    {
        $output = $output . $_;
    }
    $logfp->close;

    # If some files changed, then print them
    $output_email = $output_email . "Changed files on $system[$i]{name}:\n";
    my $temptext = join( "\n", ($output =~ m/filechange>(.*)\n/g ));
    if( $temptext eq "" )
    {
        $output_email = $output_email . "No relevant changes detected\n\n";
    }
    else
    {
        $output_email = $output_email . $temptext . "\n\n";
    }

    # Parse though the output text, reporting interesting lines
    $output_email = $output_email . 
        "Build and run results on $system[$i]{name}:\n" .
        join ("\n", ($output =~ m/setup>(.*)\n/g )) .
        "\n\n";

    $logfp->close;

    $output_email = $output_email . 
        "For more information about this build, see the log file\n" .
        "$system[$i]{phase1log}.txt attached to this message.\n\n";

    # ------------------------------------------------------------------
    # Phase 2: Analyze the results
    # 


    # Open the first phase log file
    print "$prefix: Collecting data from phase 2 on ";
    print "$system[$i]{name}...\n";
    $logfile = "$file_prefix" . "$system[$i]{phase2log}.txt";
    $logfp = new IO::File "$logfile", "r";
    if( !defined $logfp )
    {
        print "$prefix: Could not open log file\n";
        $output_email = $output_email . 
            "$prefix: Could not open log file $logfile\n";
        next;
    }

    # Read the data
    $output = "";
    while( <$logfp> )
    {
        $output = $output . $_;
    }
    $logfp->close;

    # Parse though the output text, reporting interesting lines
    $output_email = $output_email . 
        "Test results on $system[$i]{name}:\n" .
        join ("\n", ($output =~ m/autotest>(.*)\n/g )) .
        "\n\n";

    $logfp->close;

    $output_email = $output_email . 
        "For more information about this build, see the log file\n" .
        "$system[$i]{phase2log}.txt attached to this message.\n\n";

}

#
# Prepare the message formats
#

# Compose the body as a HTML message
my $html = $output_email;
$html =~ s/\n/<br>\n/g;
$html =~ s/ /&nbsp;/g;

# Color failures, wherever they are
$html =~ s/^(.*)FAIL<br>/<font color=red>$1<b>FAIL<\/b><\/font><br>/gm;
$html =~ s/^(.*)FAIL&nbsp;\*\*\*\*\*\*<br>/<font color=red>$1<b>FAIL ******<\/b><\/font><br>/gm;

# Color conditional failures
$html =~ s/(.*)FAIL&nbsp;\/&nbsp;CHECK&nbsp;ACCURACY<br>/<font color=orange>$1<b>FAIL \/ CHECK ACCURACY<\/b><\/font><br>/gm; 
$html =~ s/(.*)PASS&nbsp;\/&nbsp;CHECK&nbsp;ACCURACY<br>/<font color=orange>$1<b>PASS \/ CHECK ACCURACY<\/b><\/font><br>/gm; 

# Color pass, skipped, executed, and problem detection
$html =~ s/PASS<br>/<font color=green><b>PASS<\/b><\/font><br>/g;
$html =~ s/^(.*)SKIPPED&nbsp;\/&nbsp;NAMELIST<br>/<font color=orange>$1<b>SKIPPED \/ NAMELIST<\/b><\/font><br>/gm; 
$html =~ s/^(.*)SKIPPED&nbsp;\/&nbsp;NO&nbsp;BASELINE<br>/<font color=orange>$1<b>SKIPPED \/ NO BASELINE<\/b><\/font><br>/gm; 

$html =~ s/EXECUTED<br>/<font color=green><b>EXECUTED<\/b><\/font><br>/g;
$html =~ s/^(.*)PROBLEM&nbsp;DETECTED<br>/<font color=red>$1<b>PROBLEM DETECTED<\/b><\/font><br>/gm;

# Highlight the machine names
$html =~ s/SunOS&nbsp;/<font color=blue><b>SunOS<\/b><\/font>&nbsp;/g;
$html =~ s/AIX&nbsp;/<font color=blue><b>AIX<\/b><\/font>&nbsp;/g;
$html =~ s/Darwin&nbsp;/<font color=blue><b>Darwin<\/b><\/font>&nbsp;/g;

# Last, prepend and append the HTML 
$html = "<HTML><FONT FACE=COURIER>$html</FONT></HTML>";

#
# Send e-mail to the recipients
#
for my $i ( 0 .. $#email_to )
{
    print "Sending $email_to[$i]{format} message to $email_to[$i]{address}\n";;

    #
    # Make the subject line
    #
    my ($Second, $Minute, $Hour, $Day, $Month);
    my ($Year, $WeekDay, $DayOfYear, $IsDST);
    ($Second, $Minute, $Hour, $Day, $Month, $Year, 
        $WeekDay, $DayOfYear, $IsDST) = localtime(time);
    $Year += 1900;
    $Month += 1;

    my $subject;
    $subject = sprintf ("%04d-%02d-%02d", $Year, $Month, $Day );
    $subject = $subject . " BOB automated testing report";

    # Start the message
    my $msg = MIME::Lite->new(
        From    => $email_from,
        To      => $email_to[$i]{address}, 
        Subject => $subject,
        Type    => 'multipart/mixed');

    # Attach the appropriate format
    if( $email_to[$i]{format} eq "html" )
    {
        $msg->attach( Type => 'text/html', Data => $html );
    }
    else
    {
        $msg->attach( Type => 'text/plain', Data => $output_email );
    }

    # Attach the log files
    for $i ( 0 .. $#system )
    {
        my $logfile = "$file_prefix" . "$system[$i]{phase1log}.txt";
        $msg->attach( Type => 'TEXT', Path => $logfile, 
            Filename => "$system[$i]{phase1log}.txt",
            Disposition=>'attachment');

        $logfile = "$file_prefix" . "$system[$i]{phase2log}.txt";
        $msg->attach( Type => 'TEXT', Path => $logfile, 
            Filename => "$system[$i]{phase2log}.txt",
            Disposition=>'attachment');
    }
    $msg->send;
}


# Print the termination message
print "$prefix: Mail sent\n";


#
# Move the execution logs to this machine
#
# This part is really a temporary hack! I just want to save the output files
# locally so that I can re-run the parsing section without re-running the
# actual tests.
#

system "mkdir archived-bob/$dirname";
chdir "archived-bob/$dirname";

chdir "../..";

# Now that we're done, move the text files
system "mv $file_prefix*.txt archived-bob/$dirname";
print "$prefix: done\n\n";

##############################################################################
#
# Support Subroutines
#
##############################################################################

#
# get_currenttime
#
sub get_currenttime
{

    #
    # Return the current time as a string
    # 

    my ($Second, $Minute, $Hour, $Day, $Month);
    my ($Year, $WeekDay, $DayOfYear, $IsDST);

    # Get the all the values for current time
    ($Second, $Minute, $Hour, $Day, $Month, $Year, 
        $WeekDay, $DayOfYear, $IsDST) = localtime(time);

    # Adjust so it looks right    
    $Year += 1900;
    $Month += 1;

    # Save the result
    my $result;
    $result = sprintf ("%04d/%02d/%02d \%d:%02d:%02d", 
        $Year, $Month, $Day, $Hour, $Minute, $Second );
    return $result;

}

#
# get_timeprefix
#
sub get_timeprefix
{

    #
    # Return the current date and time as a string suitable for prefixing
    # on the logfiles we are saving
    # 

    my ($Second, $Minute, $Hour, $Day, $Month);
    my ($Year, $WeekDay, $DayOfYear, $IsDST);

    # Get the all the values for current time
    ($Second, $Minute, $Hour, $Day, $Month, $Year, 
        $WeekDay, $DayOfYear, $IsDST) = localtime(time);

    # Adjust so it looks right    
    $Year += 1900;
    $Month += 1;

    # Save the result
    my $result;
    $result = sprintf ("%04d%02d%02d-%02d%02d", 
        $Year, $Month, $Day, $Hour, $Minute );
    return $result;

}


