*&---------------------------------------------------------------------*
*& Metadata: ZGW_SALES_SERVICE_METADATA
*& Description: Service definition and metadata for Sales OData service
*& Legacy ECC Pattern: Gateway service registration and metadata configuration
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Service Registration (SICF)
*&---------------------------------------------------------------------*
SERVICE_REGISTRATION.
  SERVICE_ID = 'ZGW_SALES_SERVICE'.
  SERVICE_VERSION = '0001'.
  SERVICE_NAMESPACE = 'ZGW_SALES_NS'.
  SERVICE_TITLE = 'Sales Order Management Service'.
  SERVICE_DESCRIPTION = 'OData service for sales order management operations'.
  SICF_NODE = '/sap/opu/odata/zgw/sales'.
  SERVICE_SCHEMA_NAMESPACE = 'ZGW_SALES_SERVICE'.

  " Service class mappings
  MODEL_PROVIDER_CLASS = 'ZCL_ZGW_SALES_MPC_EXT'.
  DATA_PROVIDER_CLASS = 'ZCL_ZGW_SALES_DPC_EXT'.

  " Authentication and security
  AUTHENTICATION_TYPE = 'BASIC'.
  AUTHORIZATION_REQUIRED = 'X'.
  CSRF_TOKEN_REQUIRED = 'X'.

  " Performance settings
  CACHE_ENABLED = 'X'.
  CACHE_EXPIRY_TIME = '3600'.  " 1 hour
  MAX_EXPAND_DEPTH = '2'.
  BATCH_SUPPORTED = 'X'.

END_SERVICE_REGISTRATION.

*&---------------------------------------------------------------------*
*& Entity Data Model (EDM)
*&---------------------------------------------------------------------*
EDM_DEFINITION.

  " Schema definition
  SCHEMA_NAMESPACE = 'ZGW_SALES_SERVICE'.
  SCHEMA_ALIAS = 'ZGWSALES'.

  " Entity types
  ENTITY_TYPES:
    'SalesOrder' WITH PROPERTIES:
      SalesOrderId (Key, Edm.String, MaxLength=10),
      SalesOrderNumber (Edm.String, MaxLength=10),
      CustomerName (Edm.String, MaxLength=80),
      CustomerId (Edm.String, MaxLength=10),
      SalesOrganization (Edm.String, MaxLength=4),
      DistributionChannel (Edm.String, MaxLength=2),
      Division (Edm.String, MaxLength=2),
      SalesOrderType (Edm.String, MaxLength=4),
      CreationDate (Edm.DateTime),
      NetAmount (Edm.Decimal, Precision=15, Scale=2),
      Currency (Edm.String, MaxLength=3),
      OverallStatus (Edm.String, MaxLength=1),
      DeliveryStatus (Edm.String, MaxLength=1),
      BillingStatus (Edm.String, MaxLength=1),
      PurchaseOrderNumber (Edm.String, MaxLength=35),
      RequestedDeliveryDate (Edm.DateTime),
      PaymentTerms (Edm.String, MaxLength=4),
      TotalWeight (Edm.Decimal, Precision=13, Scale=3),
      SalesOrganizationText (Edm.String, MaxLength=20),
      OverallStatusText (Edm.String, MaxLength=60),

    'SalesOrderItem' WITH PROPERTIES:
      SalesOrderId (Key, Edm.String, MaxLength=10),
      ItemNumber (Key, Edm.String, MaxLength=6),
      ItemCategory (Edm.String, MaxLength=4),
      Material (Edm.String, MaxLength=40),
      MaterialDescription (Edm.String, MaxLength=40),
      Plant (Edm.String, MaxLength=4),
      Quantity (Edm.Decimal, Precision=13, Scale=3),
      SalesUnit (Edm.String, MaxLength=3),
      NetAmount (Edm.Decimal, Precision=15, Scale=2),
      Currency (Edm.String, MaxLength=3),
      DeliveryDate (Edm.DateTime),
      MaterialGroup (Edm.String, MaxLength=9),
      ItemStatus (Edm.String, MaxLength=1),
      ProfitCenter (Edm.String, MaxLength=10),

    'Customer' WITH PROPERTIES:
      CustomerId (Key, Edm.String, MaxLength=10),
      CustomerName (Edm.String, MaxLength=80),
      AccountGroup (Edm.String, MaxLength=4),
      Street (Edm.String, MaxLength=60),
      City (Edm.String, MaxLength=40),
      PostalCode (Edm.String, MaxLength=10),
      Country (Edm.String, MaxLength=3),
      TelephoneNumber (Edm.String, MaxLength=16),
      EmailAddress (Edm.String, MaxLength=241),
      CreditLimit (Edm.Decimal, Precision=15, Scale=2).

  " Entity sets
  ENTITY_SETS:
    SalesOrderSet (EntityType=SalesOrder),
    SalesOrderItemSet (EntityType=SalesOrderItem),
    CustomerSet (EntityType=Customer).

  " Associations
  ASSOCIATIONS:
    SalesOrderToItems (
      End1: SalesOrder(1) -> SalesOrderSet,
      End2: SalesOrderItem(*) -> SalesOrderItemSet,
      ReferentialConstraint: SalesOrderId
    ),
    SalesOrderToCustomer (
      End1: SalesOrder(*) -> SalesOrderSet,
      End2: Customer(1) -> CustomerSet,
      ReferentialConstraint: CustomerId
    ).

  " Navigation properties
  NAVIGATION_PROPERTIES:
    SalesOrder.SalesOrderItems -> SalesOrderItemSet,
    SalesOrder.Customer -> CustomerSet,
    SalesOrderItem.SalesOrder -> SalesOrderSet.

  " Function imports
  FUNCTION_IMPORTS:
    GetSalesOrdersByCustomer (
      Parameters: CustomerId (Edm.String),
      ReturnType: Collection(SalesOrder)
    ),
    CalculateOrderTotal (
      Parameters: SalesOrderId (Edm.String),
      ReturnType: Edm.Decimal
    ),
    ValidateOrder (
      Parameters: SalesOrderId (Edm.String),
      ReturnType: Edm.Boolean
    ).

END_EDM_DEFINITION.

*&---------------------------------------------------------------------*
*& Annotations for SAP Annotations
*&---------------------------------------------------------------------*
SAP_ANNOTATIONS.

  " General service annotations
  SCHEMA_VERSION = '1.0'.
  SEMANTICS = 'aggregate'.

  " Entity annotations
  ENTITY_ANNOTATIONS:
    SalesOrder:
      sap:label = 'Sales Order',
      sap:content-version = '1',
      sap:semantic = 'aggregate',
      sap:creatable = 'true',
      sap:updatable = 'true',
      sap:deletable = 'true',
      sap:pageable = 'true',
      sap:countable = 'true',

    SalesOrderItem:
      sap:label = 'Sales Order Item',
      sap:content-version = '1',
      sap:creatable = 'true',
      sap:updatable = 'true',
      sap:deletable = 'false',
      sap:pageable = 'true',

    Customer:
      sap:label = 'Customer',
      sap:content-version = '1',
      sap:creatable = 'false',
      sap:updatable = 'false',
      sap:deletable = 'false',
      sap:pageable = 'true'.

  " Property annotations
  PROPERTY_ANNOTATIONS:
    SalesOrder.SalesOrderId:
      sap:label = 'Sales Order ID',
      sap:quickinfo = 'Unique identifier for sales order',

    SalesOrder.NetAmount:
      sap:label = 'Net Amount',
      sap:unit = 'Currency',
      sap:precision = '15',
      sap:scale = '2',

    SalesOrder.Currency:
      sap:label = 'Currency',
      sap:semantics = 'currency-code',

    SalesOrderItem.Quantity:
      sap:label = 'Quantity',
      sap:unit = 'SalesUnit',
      sap:precision = '13',
      sap:scale = '3',

    SalesOrderItem.SalesUnit:
      sap:label = 'Sales Unit',
      sap:semantics = 'unit-of-measure'.

END_SAP_ANNOTATIONS.

*&---------------------------------------------------------------------*
*& OData V2 Specific Annotations
*&---------------------------------------------------------------------*
ODATA_V2_ANNOTATIONS.

  " Batch operations
  BATCH_SUPPORTED = 'true'.
  BATCH_CONTENT_ID_REFERENCES = 'true'.

  " Query options support
  QUERY_OPTIONS:
    $filter = 'true',
    $orderby = 'true',
    $top = 'true',
    $skip = 'true',
    $expand = 'true',
    $select = 'true',
    $inlinecount = 'true',
    $search = 'true'.

  " Data service version
  DATA_SERVICE_VERSION = '2.0'.
  MAX_DATA_SERVICE_VERSION = '3.0'.

END_ODATA_V2_ANNOTATIONS.

*&---------------------------------------------------------------------*
*& Security and Authorization
*&---------------------------------------------------------------------*
AUTHORIZATION_CONFIGURATION.

  " Authorization objects
  AUTH_OBJECTS:
    'V_VBAK_VKO' (Sales Order by Sales Organization),
    'V_VBAK_AAT' (Sales Order by Document Type),
    'V_KNA1_BUK' (Customer by Company Code),
    'S_USER_GRP' (User Group Authorization).

  " Field-level authorization
  FIELD_AUTHORIZATIONS:
    SalesOrder.NetAmount: 'V_VBAK_VKO',
    Customer.CreditLimit: 'F_KNA1_BUK',
    SalesOrder.CustomerName: 'V_KNA1_BUK'.

  " Operation-level authorization
  OPERATION_AUTHORIZATIONS:
    CREATE_ENTITY: 'V_VBAK_VKO',
    UPDATE_ENTITY: 'V_VBAK_VKO',
    DELETE_ENTITY: 'V_VBAK_VKO, S_USER_GRP'.

END_AUTHORIZATION_CONFIGURATION.

*&---------------------------------------------------------------------*
*& Performance and Caching
*&---------------------------------------------------------------------*
PERFORMANCE_CONFIGURATION.

  " Entity set configurations
  ENTITY_SET_CONFIG:
    SalesOrderSet:
      max_records = 1000,
      default_page_size = 50,
      cache_timeout = 1800,  " 30 minutes

    SalesOrderItemSet:
      max_records = 5000,
      default_page_size = 100,
      cache_timeout = 3600,  " 1 hour

    CustomerSet:
      max_records = 10000,
      default_page_size = 20,
      cache_timeout = 7200.  " 2 hours

  " Query optimization
  QUERY_OPTIMIZATION:
    enable_sql_hints = 'true',
    use_secondary_connection = 'false',
    parallel_processing = 'true',
    memory_management = 'optimized'.

  " Monitoring and logging
  MONITORING_CONFIG:
    performance_logging = 'true',
    error_logging = 'true',
    access_logging = 'true',
    trace_level = 'ERROR'.

END_PERFORMANCE_CONFIGURATION.