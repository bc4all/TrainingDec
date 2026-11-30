table 50100 "WS Transport Order"
{
    Caption = 'Transport Order';
    DataClassification = CustomerContent;
    LookupPageId = "WS Transport Orders";
    DrillDownPageId = "WS Transport Orders";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            NotBlank = true;
        }
        field(2; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;

            trigger OnValidate()
            var
                Customer: Record Customer;
            begin
                if Customer.Get("Customer No.") then
                    "Customer Name" := Customer.Name
                else
                    "Customer Name" := '';
            end;
        }
        field(3; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            Editable = false;
        }
        field(4; "Order Date"; Date)
        {
            Caption = 'Order Date';
        }
        field(5; "Transport Type"; Enum "WS Transport Type")
        {
            Caption = 'Transport Type';
        }
        field(6; Status; Enum "WS Transport Order Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(7; "Distance (km)"; Decimal)
        {
            Caption = 'Distance (km)';
            DecimalPlaces = 0 : 1;
            MinValue = 0;
        }
        field(8; "Total Weight (kg)"; Decimal)
        {
            Caption = 'Total Weight (kg)';
            DecimalPlaces = 0 : 2;
            Editable = false;
        }
        field(9; "Freight Amount"; Decimal)
        {
            Caption = 'Freight Amount';
            Editable = false;
        }
        field(10; "Planned Delivery Date"; Date)
        {
            Caption = 'Planned Delivery Date';
            Editable = false;
        }
        // REFACTOR 4: this field was replaced by "Transport Type" = Express.
        // It is still here and still editable. Retire it with ObsoleteState.
        field(20; "Legacy Priority"; Option)
        {
            Caption = 'Legacy Priority';
            OptionMembers = Low,Normal,High;
            OptionCaption = 'Low,Normal,High';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(Customer; "Customer No.", "Order Date")
        {
        }
    }

    trigger OnInsert()
    begin
        if "Order Date" = 0D then
            "Order Date" := WorkDate();
    end;

    trigger OnDelete()
    var
        TransportOrderLine: Record "WS Transport Order Line";
    begin
        TestField(Status, Status::Open);
        TransportOrderLine.SetRange("Order No.", "No.");
        TransportOrderLine.DeleteAll(true);
    end;
}
