page 50101 "M1 Calculator"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Tasks;
    Caption = 'Calculator scadente';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(InvoiceDate; InvoiceDate)
                {
                    ApplicationArea = All;
                    Caption = 'Data facturii';

                    trigger OnValidate()
                    begin
                        CalculateDueDate();
                    end;
                }
                field(PaymentTerm; PaymentTerm)
                {
                    ApplicationArea = All;
                    Caption = 'Termen de plata';

                    trigger OnValidate()
                    begin
                        CalculateDueDate();
                    end;
                }
                field(DueDate; DueDate)
                {
                    ApplicationArea = All;
                    Caption = 'Data scadenta';
                    Editable = false;
                }
                field(PaymentDate; PaymentDate)
                {
                    ApplicationArea = All;
                    Caption = 'Data platii';

                    trigger OnValidate()
                    begin
                        CalculateOverdueDays();
                    end;
                }
                field(OverdueDays; OverdueDays)
                {
                    ApplicationArea = All;
                    Caption = 'Zile de întârziere';
                    Editable = false;
                }
                field(Bucket; Bucket)
                {
                    ApplicationArea = All;
                    Caption = 'Interval aging';
                    Editable = false;

                }
            }
            group(PenaltyGroup)
            {
                Caption = 'Penalitate';

                field(Amount; Amount)
                {
                    ApplicationArea = All;
                    Caption = 'Suma restanta';
                    MinValue = 0;

                    trigger OnValidate()
                    begin
                        CalculatePenalty();
                    end;
                }
                field(DailyPercent; DailyPercent)
                {
                    ApplicationArea = All;
                    Caption = 'Penalitate % pe zi';
                    DecimalPlaces = 0 : 5;
                    MinValue = 0;

                    trigger OnValidate()
                    begin
                        CalculatePenalty();
                    end;
                }
                field(PenaltyAmount; PenaltyAmount)
                {
                    ApplicationArea = All;
                    Caption = 'Valoare penalitate';
                    Editable = false;
                }


            }
        }
    }

    var
        InvoiceDate: Date;
        PaymentTerm: DateFormula;
        DueDate: Date;
        PaymentDate: Date;
        OverdueDays: Integer;
        Amount: Decimal;
        DailyPercent: Decimal;
        PenaltyAmount: Decimal;
        Bucket: Text;

    local procedure CalculateDueDate()
    begin
        if InvoiceDate = 0D then
            DueDate := 0D
        else
            DueDate := CalcDate(PaymentTerm, InvoiceDate);

        CalculateOverdueDays();
    end;

    local procedure CalculateOverdueDays()
    var
        ReferenceDate: Date;
    begin
        OverdueDays := 0;

        if DueDate <> 0D then begin
            ReferenceDate := PaymentDate;
            if ReferenceDate = 0D then
                ReferenceDate := WorkDate();

            if ReferenceDate > DueDate then
                OverdueDays := ReferenceDate - DueDate;
        end;

        CalculatePenalty();

        CalculateBucket();



    end;

    local procedure CalculatePenalty()
    begin
        PenaltyAmount := Round(Amount * DailyPercent / 100 * OverdueDays, 0.01);
    end;

    local procedure CalculateBucket()
    begin

        if DueDate = 0D then
            Bucket := 'Nescadent'
        else
            case OverdueDays of

                0:
                    Bucket := 'Nescadent';
                1 .. 30:
                    Bucket := '1-30 zile';
                31 .. 60:
                    Bucket := '31-60 zile';
                61 .. 90:
                    Bucket := '61-90 zile';
                else
                    Bucket := 'Peste 90 zile';
            end;
    end;
}
