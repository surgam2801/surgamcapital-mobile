class FundBrowseCategories {
  const FundBrowseCategories._();

  static const groups = ['Equity', 'Debt', 'Hybrid', 'SIF', 'Other'];

  static const assetPaths = {
    'Equity': 'assets/data/fund_catalog/equity.json',
    'Debt': 'assets/data/fund_catalog/debt.json',
    'Hybrid': 'assets/data/fund_catalog/hybrid.json',
    'SIF': 'assets/data/fund_catalog/sif.json',
    'Other': 'assets/data/fund_catalog/other.json',
  };

  static const subcategories = {
    'Equity': [
      'Large Cap',
      'Mid Cap',
      'Small Cap',
      'Multi Cap',
      'Flexi Cap',
      'Large & Mid Cap',
      'ELSS',
      'Index',
      'Other Equity',
    ],
    'Other': ['Gold', 'International'],
  };

  static const comingSoonGroups = {'Debt', 'Hybrid', 'SIF'};
}
