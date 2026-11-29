"""Rewrites imports/identifiers in YOUR tests for the file moves in this cleanup.

Also note: CoinpathApp now lives in package:coinpath/app/coinpath_app.dart (not main.dart);
removed from AppController: deleteGoal, updateLoan; removed providers: accountsProvider,
categoriesProvider, transactionsProvider.
"""
import os, re, json, shutil, sys
MOVES={
 "features/transactions/domain/transaction_template.dart":"features/templates/domain/transaction_template.dart",
 "features/transactions/domain/template_rules.dart":"features/templates/domain/template_rules.dart",
 "features/transactions/presentation/templates/templates_view.dart":"features/templates/presentation/templates_view.dart",
 "features/transactions/presentation/templates/template_editor_sheet.dart":"features/templates/presentation/template_editor_sheet.dart",
 "features/transactions/presentation/widgets/template_selector.dart":"features/templates/presentation/template_selector.dart",
 "features/transactions/data/export_import_service.dart":"data/transaction_csv.dart",
}
RENAMES={"ExportImportService":"TransactionCsv"}
if __name__=="__main__":
    # Usage: python3 tools/migrate_test_imports.py .   (only touches test/ and integration_test/)
    root=sys.argv[1] if len(sys.argv)>1 else "."
    for base in ("test","integration_test"):
        for d,_,fs in os.walk(os.path.join(root,base)):
            for f in fs:
                if not f.endswith(".dart") or f.endswith(".g.dart"): continue
                p=os.path.join(d,f); s=open(p,encoding="utf-8").read(); o=s
                for old,new in MOVES.items():
                    s=s.replace("package:coinpath/"+old,"package:coinpath/"+new)
                for a,b in RENAMES.items(): s=re.sub(r"\b"+a+r"\b",b,s)
                if s!=o: open(p,"w",encoding="utf-8").write(s); print("rewrote",p)
