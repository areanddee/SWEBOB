#
# Test Configuration File for BOB Test Cases
# Used by autobuildrun.pl and autotest.pl
#

use strict;
package TestCases;
require Exporter;
our @ISA = qw( Exporter );
our @EXPORT = qw( );
our @EXPORT_OK = qw( $test_bti $test_hs $test_ps );


##############################################################################
#
# User Test Case Configuration Section
#
##############################################################################

# Shallow Water Equations
our $test_bti = {
    label => "swbob-bti",
    model => "swbob", 
    icn => "bti",
    plev => 1,
    res => 85,              # 341
    tstd => 288,            # 576
    ndays => 1,             # 10
    delorder => 2,          # 4
    nuflag => "FIXNU" };

# Primitive Equations
our $test_ps = {
    label => "pebob-ps",
    model => "pebob", 
    icn => "ps",
    plev => 20,
    res => 42,              # 341
    tstd => 144,            # 576
    ndays => 12,            # 10
    delorder => 4,          # 4
    nuflag => "FIXNU" };
    
our $test_hs = {
    label => "pebob-hs", 
    model => "pebob", 
    icn => "hs",
    plev => 20,
    res => 42,
    tstd => 72,
    ndays => 12,            # Usually 120
    delorder => 8,
    nuflag => "FIXNU" };


