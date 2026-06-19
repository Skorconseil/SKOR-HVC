reportextension 50100 InventoryPickReportExt extends "Picking List"
{
    dataset
    {
        add("Warehouse Activity Header")
        {
            column(SourceDocumentTxt; Format("Source Document")) { }
            column(SourceNoTxt; "Source No.") { }

            column(CustomerNameTxt; GetCustomerName("Source Document", "Source No.")) { }
            column(SalesOrderNoTxt; GetSalesOrderNo("Source Document", "Source No.")) { }
        }
    }

    local procedure GetCustomerName(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then begin
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Customer Name")
            else
                exit('GET KO: ' + SourceNo);
        end;

        exit('[NOT SALES ORDER]');
    end;

    local procedure GetSalesOrderNo(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then begin
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit('SO: ' + SalesHeader."No.")
            else
                exit('GET KO: ' + SourceNo);
        end;

        exit('[NOT SALES ORDER]');
    end;
}
