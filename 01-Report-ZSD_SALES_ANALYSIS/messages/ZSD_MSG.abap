*&---------------------------------------------------------------------*
*& Message Class: ZSD_MSG
*& Description: Message class for Sales Analysis applications
*&---------------------------------------------------------------------*

" Message Numbers and Texts:

" 001 - Information Messages
" No data found for given selection criteria

" 002 - Authorization Messages
" No authorization for sales organization &1

" 003 - ALV Display Messages
" Error occurred while displaying ALV report

" 004 - Container Messages
" Error creating ALV container

" 005 - Excel Export Messages
" Error during Excel export

" 006 - Validation Messages
" Invalid value '&2' for field '&1'

" 007 - Processing Messages
" Processing completed: &1 records processed in &2 milliseconds

" 008 - Warning Messages
" Performance warning: Processing time exceeded threshold

" 009 - Error Messages
" Critical error in sales analysis processing

" 010 - Success Messages
" Sales analysis completed successfully

" Message Attributes:
" - All messages are application messages (not system messages)
" - Support for up to 4 message variables (&1, &2, &3, &4)
" - Multi-language support enabled
" - Used by exception class ZCX_SALES_ANALYSIS_ERROR