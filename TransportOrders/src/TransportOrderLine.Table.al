table 50101 "WS Transport Order Line"
{
    Caption = 'Transport Order Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Order No."; Code[20])
        {
            Caption = 'Order No.';
            TableRelation = "WS Transport Order";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }
        field(3; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item;

            trigger OnValidate()
            var
                Item: Record Item;
            begin
                if not Item.Get("Item No.") then begin
                    Description := '';
                    "Unit Weight (kg)" := 0;
                end else begin
                    Description := Item.Description;
                    "Unit Weight (kg)" := Item."Gross Weight";
                end;
                UpdateLineWeight();
            end;
        }
        field(4; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(5; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DecimalPlaces = 0 : 5;

            trigger OnValidate()
            begin
                UpdateLineWeight();
            end;
        }
        field(6; "Unit Weight (kg)"; Decimal)
        {
            Caption = 'Unit Weight (kg)';
            DecimalPlaces = 0 : 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                UpdateLineWeight();
            end;
        }
        field(7; "Line Weight (kg)"; Decimal)
        {
            Caption = 'Line Weight (kg)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(8; Dangerous; Boolean)
        {
            Caption = 'Dangerous Goods';
        }
    }

    keys
    {
        key(PK; "Order No.", "Line No.")
        {
            Clustered = true;
        }
    }

    local procedure UpdateLineWeight()
    begin
        "Line Weight (kg)" := Round(Quantity * "Unit Weight (kg)", 0.01);
    end;
}
