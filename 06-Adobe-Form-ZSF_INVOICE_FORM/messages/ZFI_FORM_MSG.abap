*&---------------------------------------------------------------------*
*& Message Class: ZFI_FORM_MSG
*& Description: Messages for Adobe Forms invoice processing
*& Legacy ECC Pattern: Comprehensive message handling for forms
*&---------------------------------------------------------------------*

MESSAGE_CLASS ZFI_FORM_MSG.

*&---------------------------------------------------------------------*
*& Error Messages (E)
*&---------------------------------------------------------------------*
MESSAGE E001: 'No invoice data found for selection criteria'.
MESSAGE E002: 'Adobe Forms processing failed: &'.
MESSAGE E003: 'Form generation error: &'.
MESSAGE E004: 'Data provider error: &'.
MESSAGE E005: 'General form processing error: &'.
MESSAGE E006: 'Invalid form name: &'.
MESSAGE E007: 'Form interface not found for &'.
MESSAGE E008: 'Adobe Document Services unavailable'.
MESSAGE E009: 'PDF generation failed for invoice &'.
MESSAGE E010: 'Form validation failed: &'.
MESSAGE E011: 'Missing required field: &'.
MESSAGE E012: 'Invalid customer data for invoice &'.
MESSAGE E013: 'Company data not found for company code &'.
MESSAGE E014: 'No invoice items found for invoice &'.
MESSAGE E015: 'Form template & is not active'.
MESSAGE E016: 'Language & not supported for form &'.
MESSAGE E017: 'Output device & not available'.
MESSAGE E018: 'Email delivery failed for invoice &'.
MESSAGE E019: 'Print job failed for invoice &'.
MESSAGE E020: 'Archive process failed for invoice &'.

*&---------------------------------------------------------------------*
*& Warning Messages (W)
*&---------------------------------------------------------------------*
MESSAGE W001: 'Invoice & amount exceeds credit limit'.
MESSAGE W002: 'Customer & has overdue invoices'.
MESSAGE W003: 'Form variant & not found, using standard'.
MESSAGE W004: 'Partial data available for invoice &'.
MESSAGE W005: 'Email address missing for customer &'.
MESSAGE W006: 'Print preview only - document not printed'.
MESSAGE W007: 'Form processing time exceeded normal limits'.
MESSAGE W008: 'Some line items excluded from form processing'.
MESSAGE W009: 'Tax calculation differences detected'.
MESSAGE W010: 'Exchange rate missing for currency &'.
MESSAGE W011: 'Bank details incomplete for company &'.
MESSAGE W012: 'Logo image not found for company &'.
MESSAGE W013: 'Digital signature not available'.
MESSAGE W014: 'Form customizations not applied'.
MESSAGE W015: 'Background job scheduling failed'.

*&---------------------------------------------------------------------*
*& Information Messages (I)
*&---------------------------------------------------------------------*
MESSAGE I001: '& invoice(s) processed successfully'.
MESSAGE I002: 'Form generation started for invoice &'.
MESSAGE I003: 'PDF document created for invoice &'.
MESSAGE I004: 'Email sent successfully to &'.
MESSAGE I005: 'Document printed on device &'.
MESSAGE I006: 'Form archived successfully'.
MESSAGE I007: 'Processing completed for & invoices'.
MESSAGE I008: 'Form preview displayed'.
MESSAGE I009: 'Background job & scheduled successfully'.
MESSAGE I010: 'Form variant & applied successfully'.
MESSAGE I011: 'Digital watermark applied'.
MESSAGE I012: 'Multi-language processing completed'.
MESSAGE I013: 'Batch processing completed'.
MESSAGE I014: 'Form customizations loaded'.
MESSAGE I015: 'Output redirected to spool &'.

*&---------------------------------------------------------------------*
*& Success Messages (S)
*&---------------------------------------------------------------------*
MESSAGE S001: 'Invoice form processing completed successfully'.
MESSAGE S002: '& invoices processed successfully'.
MESSAGE S003: 'Form generation successful for all selected invoices'.
MESSAGE S004: 'Email delivery completed for all recipients'.
MESSAGE S005: 'Print jobs submitted successfully'.
MESSAGE S006: 'Archive process completed successfully'.
MESSAGE S007: 'Form template validation successful'.
MESSAGE S008: 'Data extraction completed successfully'.
MESSAGE S009: 'Form customization applied successfully'.
MESSAGE S010: 'Multi-copy processing completed'.
MESSAGE S011: 'Background processing initiated successfully'.
MESSAGE S012: 'Form output redirected successfully'.
MESSAGE S013: 'Digital signature applied successfully'.
MESSAGE S014: 'Tax compliance check passed'.
MESSAGE S015: 'Form localization completed'.

*&---------------------------------------------------------------------*
*& Adobe Forms Specific Messages
*&---------------------------------------------------------------------*
MESSAGE E101: 'ADS connection failed - check system configuration'.
MESSAGE E102: 'Form template compilation failed'.
MESSAGE E103: 'Adobe Reader version not supported'.
MESSAGE E104: 'Form rendering engine error'.
MESSAGE E105: 'PDF/A compliance validation failed'.
MESSAGE E106: 'Digital certificate not valid'.
MESSAGE E107: 'Form field validation error: &'.
MESSAGE E108: 'XDP template not found for form &'.
MESSAGE E109: 'Form layout rendering failed'.
MESSAGE E110: 'Font not available for language &'.

MESSAGE W101: 'Adobe Forms Designer version mismatch'.
MESSAGE W102: 'Form template needs regeneration'.
MESSAGE W103: 'Some form features not supported in this ADS version'.
MESSAGE W104: 'Form accessibility compliance warning'.
MESSAGE W105: 'Large form may cause performance issues'.

MESSAGE I101: 'Adobe Forms processing engine initialized'.
MESSAGE I102: 'Form template loaded successfully'.
MESSAGE I103: 'PDF/A compliance verified'.
MESSAGE I104: 'Interactive form features enabled'.
MESSAGE I105: 'Form accessibility features applied'.

*&---------------------------------------------------------------------*
*& Data Processing Messages
*&---------------------------------------------------------------------*
MESSAGE E201: 'Customer master data incomplete for &'.
MESSAGE E202: 'Invoice header data missing for &'.
MESSAGE E203: 'Line item data inconsistent for invoice &'.
MESSAGE E204: 'Financial calculations failed for invoice &'.
MESSAGE E205: 'Tax determination error for item &'.
MESSAGE E206: 'Currency conversion failed for &'.
MESSAGE E207: 'Price determination error for material &'.
MESSAGE E208: 'Discount calculation failed for item &'.
MESSAGE E209: 'Payment terms not found: &'.
MESSAGE E210: 'Address data incomplete for customer &'.

MESSAGE W201: 'Some customer fields not available'.
MESSAGE W202: 'Material description in default language only'.
MESSAGE W203: 'Price conditions outdated for material &'.
MESSAGE W204: 'Tax rate changed since invoice creation'.
MESSAGE W205: 'Payment terms modified since invoice date'.

MESSAGE I201: 'Customer data enrichment completed'.
MESSAGE I202: 'Material descriptions translated'.
MESSAGE I203: 'Price conditions validated'.
MESSAGE I204: 'Tax calculations verified'.
MESSAGE I205: 'Address formatting completed'.

*&---------------------------------------------------------------------*
*& Output Processing Messages
*&---------------------------------------------------------------------*
MESSAGE E301: 'Printer & not responding'.
MESSAGE E302: 'Email server connection failed'.
MESSAGE E303: 'Archive system not available'.
MESSAGE E304: 'Spool system error occurred'.
MESSAGE E305: 'Output format & not supported'.
MESSAGE E306: 'File system access denied for path &'.
MESSAGE E307: 'Network connection failed for output'.
MESSAGE E308: 'Output queue full - try again later'.
MESSAGE E309: 'Output device & not configured'.
MESSAGE E310: 'Insufficient disk space for output'.

MESSAGE W301: 'Output delayed due to system load'.
MESSAGE W302: 'Some attachments not included in email'.
MESSAGE W303: 'Print quality may be reduced'.
MESSAGE W304: 'Archive retention policy applied'.
MESSAGE W305: 'Output compressed to reduce size'.

MESSAGE S301: 'Output successfully sent to &'.
MESSAGE S302: 'Document archived with ID &'.
MESSAGE S303: 'Email queued for delivery'.
MESSAGE S304: 'Print job completed successfully'.
MESSAGE S305: 'Multiple output formats generated'.