reportextension 50100 InventoryPickReportExt extends "Picking List"
{
    dataset
    {
        add("Warehouse Activity Header")
        {
            column(SourceDocumentTxt; Format("Source Document")) { }
            column(SourceNoTxt; "Source No.") { }

            column(CustomerNameTxt; GetCustomerName("Source Document", "Source No.")) { }
            column(CustomerNoTxt; GetCustomerNo("Source Document", "Source No.")) { }
            column(SalesOrderNoTxt; GetSalesOrderNo("Source Document", "Source No.")) { }
            column(CustomerAddressTxt; GetCustomerAddress("Source Document", "Source No.")) { }
            column(CustomerAddress2Txt; GetCustomerAddress2("Source Document", "Source No.")) { }
            column(CustomerPostCodeTxt; GetCustomerPostCode("Source Document", "Source No.")) { }
            column(CustomerCityTxt; GetCustomerCity("Source Document", "Source No.")) { }
            column(CustomerCountryCodeTxt; GetCustomerCountryCode("Source Document", "Source No.")) { }
        }
        add(WhseActLine)
        {
            column(GTINTxt; GetItemGTIN("Item No.", "Variant Code", "Unit of Measure Code")) { }
        }
    }
    local procedure GetCustomerNo(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then begin
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Customer No.");
        end;

        exit('');
    end;

    local procedure GetCustomerName(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then begin
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Customer Name");
        end;

        exit('');
    end;

    local procedure GetSalesOrderNo(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then begin
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."No.");
        end;

        exit('');
    end;

    local procedure GetCustomerAddress(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Address");

        exit('');
    end;

    local procedure GetCustomerAddress2(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Address 2");

        exit('');
    end;

    local procedure GetCustomerPostCode(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Post Code");

        exit('');
    end;

    local procedure GetCustomerCity(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to City");

        exit('');
    end;

    local procedure GetCustomerCountryCode(SourceDoc: Enum "Warehouse Activity Source Document"; SourceNo: Code[20]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if SourceDoc = SourceDoc::"Sales Order" then
            if SalesHeader.Get(SalesHeader."Document Type"::Order, SourceNo) then
                exit(SalesHeader."Sell-to Country/Region Code");

        exit('');
    end;

    local procedure GetItemGTIN(ItemNo: Code[20]; VariantCode: Code[10]; UnitOfMeasureCode: Code[10]): Text
    var
        Item: Record Item;
        ReferenceNo: Text;
    begin
        if ItemNo = '' then
            exit('');

        if FindItemReferenceNo(ReferenceNo, ItemNo, VariantCode, UnitOfMeasureCode) then
            exit(ReferenceNo);

        if (UnitOfMeasureCode <> '') and FindItemReferenceNo(ReferenceNo, ItemNo, VariantCode, '') then
            exit(ReferenceNo);

        if (VariantCode <> '') and FindItemReferenceNo(ReferenceNo, ItemNo, '', UnitOfMeasureCode) then
            exit(ReferenceNo);

        if ((VariantCode <> '') or (UnitOfMeasureCode <> '')) and FindItemReferenceNo(ReferenceNo, ItemNo, '', '') then
            exit(ReferenceNo);

        if Item.Get(ItemNo) then
            exit(Item.GTIN);

        exit('');
    end;

    local procedure FindItemReferenceNo(var ReferenceNo: Text; ItemNo: Code[20]; VariantCode: Code[10]; UnitOfMeasureCode: Code[10]): Boolean
    var
        ItemReference: Record "Item Reference";
    begin
        ItemReference.SetRange("Item No.", ItemNo);
        ItemReference.SetRange("Variant Code", VariantCode);
        ItemReference.SetRange("Unit of Measure", UnitOfMeasureCode);
        ItemReference.SetRange("Reference Type", ItemReference."Reference Type"::" ");
        ItemReference.SetRange("Reference Type No.", '');
        ItemReference.SetFilter("Reference No.", '<>%1', '');

        if ItemReference.FindFirst() then begin
            ReferenceNo := ItemReference."Reference No.";
            exit(true);
        end;

        exit(false);
    end;
}
