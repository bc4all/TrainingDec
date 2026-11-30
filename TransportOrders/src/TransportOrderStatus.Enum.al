enum 50101 "WS Transport Order Status"
{
    Extensible = false;

    value(0; Open)
    {
        Caption = 'Open';
    }
    value(1; Released)
    {
        Caption = 'Released';
    }
    value(2; Shipped)
    {
        Caption = 'Shipped';
    }
}
