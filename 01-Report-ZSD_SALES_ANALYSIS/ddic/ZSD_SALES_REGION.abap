*&---------------------------------------------------------------------*
*& Data Element: ZSD_SALES_REGION
*& Description: Sales Region for Geographic Analysis
*& Domain: ZSD_SALES_REGION_DOM
*&---------------------------------------------------------------------*

" Domain Definition: ZSD_SALES_REGION_DOM
" Data Type: CHAR
" Length: 10
" Value Range:
" LOW    | HIGH   | Description
" -------|--------|-------------
" NORTH  |        | North Region
" SOUTH  |        | South Region
" EAST   |        | East Region
" WEST   |        | West Region
" OTHER  |        | Other/Unknown Region

" Data Element Definition
" Field Label:
" - Short: Region
" - Medium: Sales Region
" - Long: Geographic Sales Region
" - Heading: Sales Region

" Documentation:
" This data element represents the geographic region
" assignment based on sales organization mapping:
" - NORTH: Sales Org 1000
" - SOUTH: Sales Org 2000
" - EAST: Sales Org 3000
" - WEST: Sales Org 4000
" - OTHER: All other sales organizations