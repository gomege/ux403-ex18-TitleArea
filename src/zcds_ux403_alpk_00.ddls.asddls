@AbapCatalog.sqlViewName: 'ZCDSUX403ALPK00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 ALP Title Area'
@Analytics.query: true
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_ALPK_00
  as select from SEPM_P_SalesOrderItemCube( P_DisplayCurrency: 'USD' )
{
      @EndUserText.label: 'Sales Order'
  key SalesOrder,
      @EndUserText.label: 'Sales Order Item'
  key SalesOrderItem,
      @EndUserText.label: 'Product'
      Product,
      @EndUserText.label: 'Product Category'
      ProductCategory,
      @EndUserText.label: 'Product Type'
      ProductType,
      @EndUserText.label: 'Customer'
      @AnalyticsDetails.query.display: #TEXT_KEY
      Customer,
      @EndUserText.label: 'Gross Amount'
      GrossAmountInDisplayCurrency as GrossAmount,
      DisplayCurrency              as Currency
}
