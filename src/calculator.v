`timescale 1ns / 1ps
module Display(
    output Anode1, Anode2, Anode3, Anode4, Anode5, Anode6, Anode7
);
    assign Anode1 = 1'b1;
    assign Anode2 = 1'b1;
    assign Anode3 = 1'b1;
    assign Anode4 = 1'b1;
    assign Anode5 = 1'b1;
    assign Anode6 = 1'b1;
    assign Anode7 = 1'b1;
endmodule

module Decoder(
    input  W, B, C, D,
    output SegA, SegB, SegC, SegD, SegE, SegF, SegG
);
    assign SegA = (~W & ~B & ~C &  D) | ( B & ~C & ~D);
    assign SegB = ( B & ~C &  D) | ( B &  C & ~D);
    assign SegC = (~B &  C & ~D);
    assign SegD = (~W & ~B & ~C &  D) | ( B & ~C & ~D) | (B & C & D);
    assign SegE =   D | ( B & ~C);
    assign SegF = (~B &  C) | ( C &  D) | (~W & ~B & D);
    assign SegG = (~W & ~B & ~C) | ( B &  C &  D);
endmodule

module Full_Adder(
    input  A, B, Cin,
    output Co, S
);
    assign S  = A ^ B ^ Cin;
    assign Co = (A & B) | (Cin & (A ^ B));
endmodule

module Comp(
    input  B1, B0, Add_Sub,
    output b1, b0
);
    assign b1 = B1 ^ Add_Sub;
    assign b0 = B0 ^ Add_Sub;
endmodule

module TwoBitAddSub(
    input  A1, A0, B1, B0, Add_Sub,
    output C2, S1, S0
);
    wire b1, b0;    // B after the complement circuit
    wire C1;        // carry from bit 0 to bit 1

    Comp Complement (
        .B1(B1), .B0(B0), .Add_Sub(Add_Sub),
        .b1(b1), .b0(b0)
    );

    Full_Adder FA0 (
        .A(A0), .B(b0), .Cin(Add_Sub),
        .Co(C1), .S(S0)
    );

    Full_Adder FA1 (
        .A(A1), .B(b1), .Cin(C1),
        .Co(C2), .S(S1)
    );
endmodule

module MagCom(
    input  A1, A0, B1, B0,
    output OALB
);
    assign OALB = (~A1 & B1)
                | (~A0 & B1 & B0)
                | (~A1 & ~A0 & B0);
endmodule



module Correcting(
    input  Add_Sub, OALB, C2, S1, S0,
    output Sign, C2out, S1out, S0out
);
    wire C2DP;          
    wire unusedCarry;

    assign Sign  = Add_Sub & OALB;
    assign C2DP  = Add_Sub & ~OALB;
    assign C2out = C2 & ~C2DP;

    TwoBitAddSub Corrector (
        .A1(1'b0), .A0(1'b0),
        .B1(S1),   .B0(S0),
        .Add_Sub(Sign),
        .C2(unusedCarry), .S1(S1out), .S0(S0out)
    );
endmodule

module Calculate(
    input  B1, B0, A1, A0, Add_Sub,
    output C2out, S1out, S0out, Sign,
    output SegA, SegB, SegC, SegD, SegE, SegF, SegG,
    output Anode1, Anode2, Anode3, Anode4, Anode5, Anode6, Anode7
);
    wire tmpC2, tmpS1, tmpS0;   
    wire OALB;                  

    TwoBitAddSub AddSub (
        .A1(A1), .A0(A0), .B1(B1), .B0(B0),
        .Add_Sub(Add_Sub),
        .C2(tmpC2), .S1(tmpS1), .S0(tmpS0)
    );

    MagCom Compare (
        .A1(A1), .A0(A0), .B1(B1), .B0(B0),
        .OALB(OALB)
    );

    Correcting Correct (
        .Add_Sub(Add_Sub), .OALB(OALB),
        .C2(tmpC2), .S1(tmpS1), .S0(tmpS0),
        .Sign(Sign), .C2out(C2out), .S1out(S1out), .S0out(S0out)
    );
        
    Decoder Dec (
        .W(1'b0), .B(C2out), .C(S1out), .D(S0out),
        .SegA(SegA), .SegB(SegB), .SegC(SegC), .SegD(SegD),
        .SegE(SegE), .SegF(SegF), .SegG(SegG)
    );

    Display Disp (
        .Anode1(Anode1), .Anode2(Anode2), .Anode3(Anode3), .Anode4(Anode4),
        .Anode5(Anode5), .Anode6(Anode6), .Anode7(Anode7)
    );
endmodule