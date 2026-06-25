pageextension 50107 "Inventory Picks List Ext" extends "Inventory Picks"
{
    layout
    {
        addafter("Source No.")
        {
            field("SO Customer Name"; Rec."SO Customer Name")
            {
                ApplicationArea = Warehouse;
                Caption = 'SO Customer Name';
                ToolTip = 'Specifies the customer name from the linked sales order.';
                Editable = false;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("SO Customer Name");
    end;
}