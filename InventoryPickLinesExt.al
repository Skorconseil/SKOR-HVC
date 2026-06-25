pageextension 50103 "InventoryPickLinesExt" extends "Invt. Pick Subform"
{
    layout
    {
        addafter(Quantity)
        {
            field("SO Qty. Ordered"; Rec."SO Qty. Ordered")
            {
                ApplicationArea = Warehouse;
                Caption = 'SO Qty. Ordered';
                ToolTip = 'Specifies the original quantity ordered on the linked sales order line.';
                StyleExpr = QtyMismatchStyle;
            }

            field("SO Qty. Diff."; SOQtyDiff)
            {
                ApplicationArea = Warehouse;
                Caption = 'SO Qty. Diff.';
                ToolTip = 'Specifies the difference between the original sales order quantity and the inventory pick quantity.';
                Editable = false;
                DecimalPlaces = 0 : 5;
                StyleExpr = QtyMismatchStyle;
            }
        }
    }

    var
        QtyMismatchStyle: Text;
        SOQtyDiff: Decimal;

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields("SO Qty. Ordered");
        SOQtyDiff := Rec."SO Qty. Ordered" - Rec.Quantity;

        if (Rec."SO Qty. Ordered" <> 0) and (SOQtyDiff <> 0) then
            QtyMismatchStyle := 'Unfavorable' 
        else
            QtyMismatchStyle := 'None';
    end;
}
