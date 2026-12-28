page 50102 "Installments"
{
    ApplicationArea = All;
    Caption = 'Repartizare pe 12 luni';
    PageType = Card;
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TotalAmount; TotalAmount)
                {
                    ApplicationArea = All;
                    Caption = 'Suma totala';
                    MinValue = 0;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowInstallments)
            {
                ApplicationArea = All;
                Caption = 'Arata ratele';

                trigger OnAction()
                var
                    Result: TextBuilder;
                    Monthly: Decimal;
                    Installment: Decimal;
                    Allocated: Decimal;
                    i: Integer;
                begin
                    Monthly := Round(TotalAmount / 12, 0.01);

                    for i := 1 to 12 do begin
                        if i < 12 then
                            Installment := Monthly
                        else
                            Installment := TotalAmount - Allocated;

                        Allocated += Installment;
                        Result.AppendLine(StrSubstNo('Rata %1: %2', i, Format(Installment, 0, '<Precision,2:2><Standard Format,0>')));
                    end;

                    Result.AppendLine(StrSubstNo('Total: %1', Format(Allocated, 0, '<Precision,2:2><Standard Format,0>')));
                    Message(Result.ToText());
                end;
            }
        }
        area(Promoted)
        {
            actionref(ShowInstallments_Promoted; ShowInstallments)
            {
            }
        }
    }

    var
        TotalAmount: Decimal;
}
