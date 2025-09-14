*&---------------------------------------------------------------------*
*& Message Class: ZGW_SALES_MSG
*& Description: Messages for OData Sales Service
*& Legacy ECC Pattern: Gateway service message handling
*&---------------------------------------------------------------------*

MESSAGE_CLASS ZGW_SALES_MSG.

*&---------------------------------------------------------------------*
*& Error Messages (E)
*&---------------------------------------------------------------------*
MESSAGE E001: 'Sales order & not found'.
MESSAGE E002: 'Customer & not found'.
MESSAGE E003: 'Invalid sales organization &'.
MESSAGE E004: 'No authorization for sales organization &'.
MESSAGE E005: 'Sales order & cannot be modified'.
MESSAGE E006: 'Sales order & is blocked for processing'.
MESSAGE E007: 'Invalid material & in item &'.
MESSAGE E008: 'Plant & not found for material &'.
MESSAGE E009: 'Insufficient stock for material & in plant &'.
MESSAGE E010: 'Invalid quantity & for item &'.
MESSAGE E011: 'Customer & is blocked for sales'.
MESSAGE E012: 'Credit limit exceeded for customer &'.
MESSAGE E013: 'Invalid payment terms & for customer &'.
MESSAGE E014: 'Sales order type & not allowed'.
MESSAGE E015: 'Distribution channel & not maintained for customer &'.
MESSAGE E016: 'Division & not maintained for customer &'.
MESSAGE E017: 'Material & not maintained for sales organization &'.
MESSAGE E018: 'Invalid delivery date & for item &'.
MESSAGE E019: 'Pricing could not be determined for item &'.
MESSAGE E020: 'Tax calculation failed for item &'.

*&---------------------------------------------------------------------*
*& Gateway Specific Error Messages
*&---------------------------------------------------------------------*
MESSAGE E101: 'OData service initialization failed'.
MESSAGE E102: 'Invalid OData query: &'.
MESSAGE E103: 'Entity set & not found'.
MESSAGE E104: 'Entity type & not supported'.
MESSAGE E105: 'Navigation property & not found'.
MESSAGE E106: 'Association & not defined'.
MESSAGE E107: 'Function import & not found'.
MESSAGE E108: 'Invalid entity key: &'.
MESSAGE E109: 'Batch operation failed for changeset &'.
MESSAGE E110: 'Deep insert operation not supported for entity &'.
MESSAGE E111: 'Expand operation failed for navigation &'.
MESSAGE E112: 'Filter operation failed: &'.
MESSAGE E113: 'Invalid skip value: &'.
MESSAGE E114: 'Invalid top value: &'.
MESSAGE E115: 'Orderby operation failed: &'.
MESSAGE E116: 'Select operation not supported for property &'.
MESSAGE E117: 'Search operation failed: &'.
MESSAGE E118: 'Count operation failed for entity set &'.
MESSAGE E119: 'CSRF token validation failed'.
MESSAGE E120: 'Content-Type not supported: &'.

*&---------------------------------------------------------------------*
*& BAPI Integration Error Messages
*&---------------------------------------------------------------------*
MESSAGE E201: 'BAPI call failed: &'.
MESSAGE E202: 'Sales order creation failed via BAPI'.
MESSAGE E203: 'Sales order update failed via BAPI'.
MESSAGE E204: 'Sales order deletion failed via BAPI'.
MESSAGE E205: 'Item creation failed for sales order &'.
MESSAGE E206: 'Item update failed for item & in sales order &'.
MESSAGE E207: 'Item deletion failed for item & in sales order &'.
MESSAGE E208: 'Customer data retrieval failed via BAPI'.
MESSAGE E209: 'Material availability check failed'.
MESSAGE E210: 'Pricing determination failed via BAPI'.
MESSAGE E211: 'Credit check failed for customer &'.
MESSAGE E212: 'Document flow update failed'.
MESSAGE E213: 'Change document creation failed'.
MESSAGE E214: 'Workflow trigger failed for sales order &'.
MESSAGE E215: 'Output determination failed for sales order &'.

*&---------------------------------------------------------------------*
*& Data Validation Error Messages
*&---------------------------------------------------------------------*
MESSAGE E301: 'Required field & is missing'.
MESSAGE E302: 'Field & contains invalid value: &'.
MESSAGE E303: 'Date field & is invalid: &'.
MESSAGE E304: 'Numeric field & is invalid: &'.
MESSAGE E305: 'Field length exceeded for field &'.
MESSAGE E306: 'Currency & is not valid'.
MESSAGE E307: 'Unit of measure & is not valid'.
MESSAGE E308: 'Decimal precision exceeded for field &'.
MESSAGE E309: 'Value & not allowed for field &'.
MESSAGE E310: 'Combination of & and & is not valid'.

*&---------------------------------------------------------------------*
*& Authorization Error Messages
*&---------------------------------------------------------------------*
MESSAGE E401: 'No authorization to read sales order &'.
MESSAGE E402: 'No authorization to create sales orders'.
MESSAGE E403: 'No authorization to modify sales order &'.
MESSAGE E404: 'No authorization to delete sales order &'.
MESSAGE E405: 'No authorization for customer &'.
MESSAGE E406: 'No authorization for sales organization &'.
MESSAGE E407: 'No authorization for distribution channel &'.
MESSAGE E408: 'No authorization for division &'.
MESSAGE E409: 'No authorization to access sensitive customer data'.
MESSAGE E410: 'User & not authorized for OData service access'.

*&---------------------------------------------------------------------*
*& Warning Messages (W)
*&---------------------------------------------------------------------*
MESSAGE W001: 'Sales order & has incomplete data'.
MESSAGE W002: 'Customer & has outstanding payments'.
MESSAGE W003: 'Material & is planned for discontinuation'.
MESSAGE W004: 'Delivery date & may not be achievable'.
MESSAGE W005: 'Stock level low for material & in plant &'.
MESSAGE W006: 'Price conditions outdated for material &'.
MESSAGE W007: 'Customer & requires special approval'.
MESSAGE W008: 'Sales order & exceeds normal order value'.
MESSAGE W009: 'Partial delivery expected for item &'.
MESSAGE W010: 'Alternative material & available for item &'.
MESSAGE W011: 'OData query result truncated to & records'.
MESSAGE W012: 'Some properties not available in offline mode'.
MESSAGE W013: 'Expand operation partially successful'.
MESSAGE W014: 'Filter condition & ignored due to performance'.
MESSAGE W015: 'Cache data may be outdated'.

*&---------------------------------------------------------------------*
*& Information Messages (I)
*&---------------------------------------------------------------------*
MESSAGE I001: 'Sales order & created successfully'.
MESSAGE I002: 'Sales order & updated successfully'.
MESSAGE I003: 'Sales order & deleted successfully'.
MESSAGE I004: 'Item & added to sales order &'.
MESSAGE I005: 'Item & updated in sales order &'.
MESSAGE I006: 'Customer data retrieved successfully'.
MESSAGE I007: 'OData query executed successfully'.
MESSAGE I008: 'Batch operation completed successfully'.
MESSAGE I009: 'Deep insert operation completed for sales order &'.
MESSAGE I010: 'Navigation data loaded for &'.
MESSAGE I011: 'Function import & executed successfully'.
MESSAGE I012: 'Entity count: & records'.
MESSAGE I013: 'Cache refreshed for entity set &'.
MESSAGE I014: 'Metadata updated successfully'.
MESSAGE I015: 'Service registered successfully'.

*&---------------------------------------------------------------------*
*& Success Messages (S)
*&---------------------------------------------------------------------*
MESSAGE S001: 'Operation completed successfully'.
MESSAGE S002: '& sales orders processed'.
MESSAGE S003: 'Data synchronization completed'.
MESSAGE S004: 'Batch processing completed successfully'.
MESSAGE S005: 'Performance monitoring data collected'.
MESSAGE S006: 'OData service health check passed'.
MESSAGE S007: 'Cache optimization completed'.
MESSAGE S008: 'Security audit passed'.
MESSAGE S009: 'Service configuration validated'.
MESSAGE S010: 'All entity sets loaded successfully'.

*&---------------------------------------------------------------------*
*& Performance and System Messages
*&---------------------------------------------------------------------*
MESSAGE W101: 'Query execution time exceeded threshold: & ms'.
MESSAGE W102: 'Large result set detected: & records'.
MESSAGE W103: 'Memory consumption high for operation &'.
MESSAGE W104: 'Database connection pool utilization: &%'.
MESSAGE W105: 'Service response time degraded'.

MESSAGE I101: 'Query optimized using database hints'.
MESSAGE I102: 'Parallel processing enabled for operation &'.
MESSAGE I103: 'Caching improved response time by &%'.
MESSAGE I104: 'Connection pooling active'.
MESSAGE I105: 'Performance monitoring activated'.

MESSAGE E501: 'Database connection failed'.
MESSAGE E502: 'Memory allocation failed'.
MESSAGE E503: 'System resource exhausted'.
MESSAGE E504: 'Network timeout during operation &'.
MESSAGE E505: 'Service temporarily unavailable'.

*&---------------------------------------------------------------------*
*& Integration Messages
*&---------------------------------------------------------------------*
MESSAGE I201: 'External system integration successful'.
MESSAGE I202: 'Data replication completed'.
MESSAGE I203: 'Synchronous processing completed'.
MESSAGE I204: 'Asynchronous job & scheduled'.
MESSAGE I205: 'Change document & created'.

MESSAGE W201: 'External system response delayed'.
MESSAGE W202: 'Data replication partially successful'.
MESSAGE W203: 'Some related data not available'.
MESSAGE W204: 'Integration timeout - using cached data'.
MESSAGE W205: 'External service degraded performance'.

MESSAGE E601: 'External system integration failed'.
MESSAGE E602: 'Data replication error: &'.
MESSAGE E603: 'Synchronization conflict detected'.
MESSAGE E604: 'Change document creation failed'.
MESSAGE E605: 'Business workflow trigger failed'.