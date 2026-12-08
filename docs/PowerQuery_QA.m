// QA_FinancialCategories: create as a reference to FactFinancials.
let
    Source = FactFinancials,
    KeepCategory = Table.SelectColumns(Source, {"FinancialCategory"}),
    DistinctCategories = Table.Distinct(KeepCategory, {"FinancialCategory"}),
    Sorted = Table.Sort(DistinctCategories, {{"FinancialCategory", Order.Ascending}})
in
    Sorted

// QA_Duplicates_FactFinancials: create as a separate reference.
let
    Source = FactFinancials,
    KeepKeys = Table.SelectColumns(Source, {"PeriodDate", "BranchID", "FinancialCategory"}),
    GroupKeys = Table.Group(
        KeepKeys,
        {"PeriodDate", "BranchID", "FinancialCategory"},
        {{"RowCount", each Table.RowCount(_), Int64.Type}}
    ),
    DuplicatesOnly = Table.SelectRows(GroupKeys, each [RowCount] > 1)
in
    DuplicatesOnly
