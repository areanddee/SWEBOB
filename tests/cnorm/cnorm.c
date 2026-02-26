
//
// cnorm.c
//
// BOB Model "Compare Norms" Program
//
// This program is used by the BOB automated testing system to analyze the
// output from the model. BOB produces a series of binary .t, .u, and .z files 
// for each step of execution. This programs computes the 2-norm between the
// baseline file and the recent output to determine if the file has changed.
//

#include <math.h>
#include <stdio.h>
#include <string.h>
#include "cnorm.h"

#define MAX_STRING 255

//
// Globals
//
struct FILESTRUCT *filelist;        // A list of all files for processing

//
// main
//
int main( int argc, char *argv[] )
{

    // Important locals
    char dirname_baseline[MAX_STRING];
    char dirname_compare[MAX_STRING];
    char file_prefix[MAX_STRING];
    int file_count;

    // Iterators and other variables
    int i;
    double result;
    FILE *fp;

    // Make sure we have command line arguments
    if( argc != 5 )
    {
        printf( "cnorm: Missing command line arguments\n" );
        printf ("Usage 'cnorm <baseline-dir> <compare-dir> <prefix> <count>\n");
        return 1;
    }

    // Get the parameters
    strncpy( dirname_baseline, argv[1], MAX_STRING );
    strncpy( dirname_compare, argv[2], MAX_STRING );
    strncpy( file_prefix, argv[3], MAX_STRING );
    file_count = atoi( argv[4] );
    
    // Adjust the paths
    if( dirname_baseline[ strlen( dirname_baseline ) - 1 ] != '/' )
    {
        strcat( dirname_baseline, "/" );
    }
    if( dirname_compare[ strlen( dirname_compare ) - 1 ] != '/' )
    {
        strcat( dirname_compare, "/" );
    }

    // Print the data
    printf( "cnorm: Norm comparison setup:\n" );
    printf( " Baseline dir: %s\n", dirname_baseline );
    printf( " Compare dir:  %s\n", dirname_compare );
    printf( " File prefix:  %s\n", file_prefix );
    printf( " File count:   %i\n", file_count );

    if( file_count <=0 || file_count >= 1025 )
    {
        printf( "cnorm: File count %i must be between 1 and 1024\n", 
                file_count );
        return 1;
    }

    //
    // Build the filelist and check for file placement
    //
    filelist = (struct FILESTRUCT *)
        malloc( sizeof( struct FILESTRUCT ) * file_count );
    for( i = 0; i < file_count; i++ )
    {
        // Make the filename
        sprintf( filelist[i].baseline, "%s%s%04i", 
                dirname_baseline, file_prefix, i );
        sprintf( filelist[i].compare, "%s%s%04i", 
                dirname_compare, file_prefix, i );

        // Make sure that the file exists
        fp = fopen( filelist[i].baseline, "r" );
        if( fp == 0 )
        {
            printf( "cnorm: Error - baseline file %s does not exist\n", 
                    filelist[i].baseline );
            free( filelist );
            return 1;
        }
        fclose( fp );
        fp = fopen( filelist[i].compare, "r" );
        if( fp == 0 )
        {
            printf( "cnorm: Error - compare file %s does not exist\n", 
                    filelist[i].baseline );
            free( filelist );
            return 1;
        }
    } // File name generation and check loop

    //
    // Compute the max of the norms
    //
    for( i = 0; i < file_count; i++ )
    {
        result = norm_files( filelist[i].baseline, filelist[i].compare );
        printf( "file %3i value %15.9f\n", i, result );
    }

    // Clean up and leave
    free( filelist );
    printf( "cnorm: Done\n\n" );
    return 0;

}

//////////////////////////////////////////////////////////////////////////////
//
// Main Subroutines
//
//////////////////////////////////////////////////////////////////////////////

//
// norm_files
//
double norm_files( char *baseline, char *compare )
{

    //
    // This procedure opens the baseline and compare files, reads the data, and
    // computes the 2-norm. The result is returned.
    //

    int i;

    FILE *bfp;      // Baseline file pointer
    FILE *cfp;      // Compare file pointer

    long blen;      // Length-of-file indicators
    long clen;  
    long templong;

    double bdata;   // Incoming data
    double cdata;

    // Norm construction
    double norm = 0;
    double value = 0;

    //
    // Open the files
    //
    bfp = fopen( baseline, "r" );
    cfp = fopen( compare, "r" );
    if( bfp == NULL || cfp == NULL )
    {
        printf( "cnorm: One of the files could not be reopened\n" );
        abort( 2 );
    }

    //
    // Get the header characters
    //
    fread( &blen, sizeof( long ), 1, bfp ); blen = blen / 8;
    fread( &clen, sizeof( long ), 1, cfp ); clen = clen / 8;
    if( blen != clen )
    {
        printf( "cnorm: Data/baseline files have different element counts:\n");
        printf( "Baseline file has %i elements\n", blen );
        printf( "Compare file has %i elements\n", clen );
        printf( "cnorm: Critical error, terminating\n" );
        abort( 2 );
    }

    // 
    // Read the data
    //
    for( i = 0; i < blen; i++ )
    {
        // Get the data
        fread( &bdata, sizeof( double ), 1, bfp );
        fread( &cdata, sizeof( double ), 1, cfp );

        // Compute partial component
        value = ( bdata - cdata );
        value = value * value;
        norm = norm + value;
    }

    // Finish the norm
    norm = sqrt( norm );

    //
    // Make sure the last digit matches the length
    //
    fread( &templong, sizeof( long ), 1, bfp ); templong = templong / 8;
    if( templong != blen )
    {
        printf( "cnorm: Compare data file parsing error:\n");
        printf( "Expected %i elements, final check indicated %i elements\n", 
                clen, templong );
        printf( "cnorm: Critical error, terminating\n" );
        abort( 2 );
    }
    fread( &templong, sizeof( long ), 1, cfp ); templong = templong / 8;
    if( templong != clen )
    {
        printf( "cnorm: Compare data file parsing error:\n");
        printf( "Expected %i elements, final check indicated %i elements\n", 
                clen, templong );
        printf( "cnorm: Critical error, terminating\n" );
        abort( 2 );
    }

    // Clean up and leave
    fclose( bfp );
    fclose( cfp );
    return norm;

}
