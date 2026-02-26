//
// cnorm.h
// Bob Model "Compare Norms" header
//

struct FILESTRUCT
{
	char baseline[255];
	char compare[255];
	char exists;
	double result;
};

//
// Prototypes
//

// norm_files
// Returns the 2-norm between the series of data in the specified files
double norm_files( char *baseline, char *compare );



