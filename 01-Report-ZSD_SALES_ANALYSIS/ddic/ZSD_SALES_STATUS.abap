*&---------------------------------------------------------------------*
*& Data Element: ZSD_SALES_STATUS
*& Description: Sales Status for Sales Analysis
*& Domain: ZSD_SALES_STATUS_DOM
*&---------------------------------------------------------------------*

" Domain Definition: ZSD_SALES_STATUS_DOM
" Data Type: CHAR
" Length: 10
" Value Range:
" LOW    | HIGH   | Description
" -------|--------|-------------
" HIGH   |        | High Value Sales
" MEDIUM |        | Medium Value Sales
" LOW    |        | Low Value Sales

" Data Element Definition
" Field Label:
" - Short: Status
" - Medium: Sales Status
" - Long: Sales Performance Status
" - Heading: Sales Status

" Documentation:
" This data element represents the sales performance status
" categorization based on net value thresholds:
" - HIGH: Net value >= 10,000
" - MEDIUM: Net value >= 5,000 and < 10,000
" - LOW: Net value < 5,000