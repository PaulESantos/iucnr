# Check for Missing Values in a Vector

Validates that a given vector is not `NULL`, is atomic, and does not
contain missing values.

## Usage

``` r
check_missing_values(splist)
```

## Arguments

- splist:

  A vector to check for missing values.

## Value

A logical value: `FALSE` if missing values are found, otherwise nothing
is returned (invisible).

## Details

This function stops execution if the input is `NULL` or not a vector. If
missing values are found, it issues a warning and returns `FALSE`.

## Note

This function is intended for internal use within the `iucnr` package.
