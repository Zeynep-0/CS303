
module battleship (
input            clk  ,
input            rst  ,
input            start,
input      [1:0] X    ,
input      [1:0] Y    ,
input            pAb  ,
input            pBb  ,
output reg [7:0] disp0,
output reg [7:0] disp1,
output reg [7:0] disp2,
output reg [7:0] disp3,
output reg [7:0] led
);

/* Your design goes here. */


reg Z;
reg[15:0] matrixA;
reg[15:0] matrixB;
reg[5:0] timer;
reg[5:0] timer1;
reg[3:0] state;
reg [1:0] input_count;
reg [2:0] scoreA;
reg [2:0] scoreB;

parameter IDLE = 4'b0000, SHOW_A= 4'b0001, A_IN = 4'b0010, ERROR_A = 4'b0100,
SHOW_B = 4'b1000, B_IN = 4'b0011, ERROR_B = 4'b1011, SHOW_SCORE = 4'b0110, A_SHOOT = 4'b0101,
A_SINK = 4'b0111, A_WIN = 4'b1001, B_SHOOT = 4'b1010, B_SINK = 4'b1100, B_WIN = 4'b1111;

always @ (posedge clk)
begin
if(rst)
begin
 Z <= 0;
 input_count <= 2'b0;
 timer <= 0;
 scoreA <= 0;
 scoreB <= 0;
 matrixA <= 0;
 matrixB <= 0;
 state <= IDLE;
 timer1 <= 0;
end
else
begin
 case (state)
 IDLE: begin
   if(start)
   begin
     timer <= 0;
     state<=SHOW_A;
   end
   else
   begin
     state<=IDLE;
     timer <= timer;
   end
 end
 SHOW_A:
 begin
   timer <= timer + 1;
   if(!(timer == 6'd50))
   begin
     state<=SHOW_A;
   end
   else
   begin
     state <= A_IN;
   end
 end
 A_IN: begin
   if(pAb) begin
     if(matrixA[4*X+Y])
     begin
       timer <= 0;
       state <= ERROR_A;
     end
     else if(input_count > 2) begin
      matrixA[4*X+Y]<=1;
       timer <= 0;
       input_count <= 0;
       state <= SHOW_B;
     end
     else
     begin
       matrixA[4*X+Y]<=1;
       input_count <= input_count + 1;
       state <= A_IN;
       timer <= timer;
     end
   end
   else
   begin
     state <= A_IN;
   end
 end
 ERROR_A: begin
   if(!(timer == 6'd50)) begin
     state <= ERROR_A;
     timer <= timer +1;
   end
   else begin
     state <= A_IN;
     timer <= timer;
   end
 end
 SHOW_B: begin
   if(!(timer == 6'd50)) begin
     state<=SHOW_B;
     timer<= timer + 1;
   end
   else begin
     state <= B_IN;
     timer <= timer;
   end
 end
 B_IN: begin
   if(pBb)
   begin
     if(matrixB[4*X+Y])
     begin
       timer <= 0;
       state <= ERROR_B;
     end
     else if(input_count > 2)
     begin
      matrixB[4*X+Y]<=1;
       timer <= 0;
       input_count <= 0;
       state <= SHOW_SCORE;
     end
     else
     begin
       matrixB[4*X+Y]<=1;
       input_count <= input_count + 1;
       state <= B_IN;
       timer <= timer;
     end
   end
   else
   begin
     state <= B_IN;
   end
 end
 ERROR_B: begin
 
   if(!(timer == 6'd50)) begin
     state <= ERROR_B;
     timer <= timer +1;
   end
   else begin
     state <= B_IN;
     timer <= timer;
   end
 end
 SHOW_SCORE:  begin
 
   if(!(timer == 6'd50)) begin
     state <= SHOW_SCORE;
     timer <= timer + 1;
   end
   else begin
     state <= A_SHOOT;
     timer <= timer;
   end
 end
 A_SHOOT: begin
 
   if(pAb) begin
     if(matrixB[4*X+Y]) begin
       scoreA <= scoreA + 1;
       Z <= matrixB[4*X + Y];
       matrixB[4*X+Y]<=0;
       timer <= 0;
       state <= A_SINK;
     end
     else begin
       Z <= matrixB[4*X+Y];
       timer <= 0;
       state <= A_SINK;
     end
   end
   else begin
     state <= A_SHOOT;
   end
 end




 A_SINK: begin
   if(!(timer == 6'd50)) begin
     state <= A_SINK;
     timer <= timer + 1;
   end
   else if(scoreA > 3)begin
     timer <= 0;
     timer1 <= 0;
     state <= A_WIN;
   end
   else begin
     state <= B_SHOOT;
   end
 end




 A_WIN: begin
 if (!(timer == 6'd50))
 begin
   timer<= timer + 1;
   timer1 <= timer1;
 end
 else begin
     if (!(timer1 == 6'd50))
   begin
     timer1<= timer1 + 1;
     timer<= timer;
   end
   else
   begin
     timer<=0;
     timer1<=0;
   end
   end




 state<=A_WIN;
 end
 B_SHOOT: begin




     if(pBb)
     begin
       if(matrixA[4*X+Y]) begin
         scoreB <= scoreB + 1;
         Z <= matrixA[4*X + Y];
         matrixA[4*X+Y] <= 0;
         timer <= 0;
         state <= B_SINK;
       end
       else
       begin
         Z <= matrixA[4*X+Y];
         timer <= 0;
         state <= B_SINK;
       end
     end
     else begin
       state <= B_SHOOT;
     end
 
   end
 B_SINK: begin
     if(!(timer == 6'd50)) begin
       state <= B_SINK;
       timer <= timer + 1;
     end
     else if(scoreB > 3)begin
       timer <= 0;
       timer1 <= 0;
       state <= B_WIN;
     end
     else begin
       state <= A_SHOOT;
     end
 end
 B_WIN: begin
 if (!(timer == 6'd50))
 begin
   timer<= timer + 1;
   timer1 <= timer1;
 end
 else begin
    if (!(timer1 == 6'd50))
   begin
     timer1<= timer1 + 1;
     timer<= timer;
   end
   else
   begin
     timer<=0;
     timer1<=0;
   end
 end
 state<=B_WIN;
 end

endcase
end
end


always@(*)
begin

case(state)
IDLE:
begin
   disp0  = 8'b01111001;
   disp1  = 8'b00111000;
   disp2  = 8'b01011110;
   disp3  = 8'b00000110;
   led    = 8'b10011001;
end

SHOW_A:
begin
   disp3  = 8'b01110111;
   disp2  = 8'b00000000;
   disp1  = 8'b00000000;
   disp0 = 8'b00000000;
   led   = 8'b10000000;

   if(!(timer == 6'd50))
   begin
      led = 8'b00000000;
   end
   else
   begin
       led = 8'b10000000;
   end
end


A_IN:
begin
   disp3 = 8'b00000000;
   disp2 = 8'b00000000;
  
   led[7] =  1'b1 ;
   led[5] = input_count[1];
   led[4] = input_count[0];


   led[6] =  1'b0 ;
   led[3] =  1'b0 ;
   led[2] =  1'b0 ;
   led[1] =  1'b0 ;
   led[0] =  1'b0 ;

if(X == 0)
begin
 disp1 = 8'b00111111;
end
else if(X == 1)
begin
 disp1 = 8'b00000110;
end
else if(X == 2)
begin
 disp1 = 8'b01011011;
end
else if(X == 3) begin
 disp1 = 8'b01001111;
end
else
 begin
   disp1 = 8'b00000000;
 end


if(Y == 0)begin
   disp0 = 8'b00111111;
 end
else if(Y == 1) begin
 disp0 = 8'b00000110;
end
else if(Y == 2)
begin
 disp0 = 8'b01011011;
end
else if(Y == 3)
begin
 disp0 = 8'b01001111;
end
else
 begin
   disp0 = 8'b00000000;
 end
end

ERROR_A:
begin
   disp0 = 8'b01011100;
   disp1 = 8'b01010000;
   disp2 = 8'b01010000;
   disp3 = 8'b01111001;
   led   = 8'b10011001;
end

SHOW_B:
begin
led =8'b 10011001;
disp3 = 8'b01111100;
disp2 = 8'b00000000;
disp1 = 8'b00000000;
disp0 = 8'b00000000;
end

B_IN:
begin
   disp3 = 8'b00000000;
   disp2 = 8'b00000000;



   led[1] = 1'b0;
   led[4] = 1'b0;
   led[5] = 1'b0;
   led[6] = 1'b0;
   led[7] = 1'b0;

   led[0] = 1'b1;
   led[3] = input_count[1];
   led[2] = input_count[0];


   if(X == 0)begin
     disp1 =8'b00111111;
   end
   else if(X == 1) begin
     disp1 = 8'b00000110;
   end
   else if(X == 2) begin
     disp1 = 8'b01011011;
   end
   else if(X == 3) begin
     disp1 = 8'b01001111;
   end
   else
     begin
       disp1 = 8'b00000000;
     end

   if(Y == 0)begin
     disp0 = 8'b00111111;
   end
   else if(Y == 1) begin
     disp0 = 8'b00000110;
   end
   else if(Y == 2) begin
     disp0 = 8'b01011011;
   end
   else if(Y == 3) begin
     disp0 = 8'b01001111;
   end
   else
     begin
       disp0 = 8'b01001111;
     end
end


ERROR_B:
begin
disp0 = 8'b01011100;
disp1 = 8'b01010000;
disp2 = 8'b01010000;
disp3 = 8'b01111001;
led   = 8'b10011001;
end
SHOW_SCORE:
begin
disp0 = 8'b00111111;
disp1 = 8'b01000000;
disp2 = 8'b00111111;
disp3 = 8'b00000000;
led   = 8'b10011001;
end




A_SHOOT:
begin
disp2 = 8'b00000000;
disp3 = 8'b00000000;
led[7] = 1;
led[0] = 0;
led[1] = 0;
led[6] = 0;
led[5] = scoreA[1];
led[4] = scoreA[0];
led[3] = scoreB[1];
led[2] = scoreB[0];
if(X == 0)begin
 disp1 =8'b00111111;
end
else if(X == 1) begin
 disp1 = 8'b00000110;
end
else if(X == 2) begin
 disp1 = 8'b01011011;
end
else if(X == 3) begin
 disp1 = 8'b01001111;
end
else
 begin
   disp1 = 8'b00000000;
 end


if(Y == 0)begin
 disp0 = 8'b00111111;
end
else if(Y == 1) begin
 disp0 = 8'b00000110;
end
else if(Y == 2) begin
 disp0 = 8'b01011011;
end
else if(Y == 3) begin
 disp0 = 8'b01001111;
end
else
 begin
   disp0 = 8'b00000000;
 end
end


A_SINK:
begin
if(!(timer == 6'd50))
begin
  disp3 = 8'b00000000;
   if(Z) begin
    
     led   = 8'b11111111;
     disp1 = 8'b01000000;
     if (scoreA == 0) begin
       disp2 = 8'b00111111;
     end
     else if(scoreA == 1) begin
       disp2 = 8'b00000110;
     end
     else if(scoreA == 2) begin
       disp2 = 8'b01011011;
     end
     else if(scoreA == 3) begin
       disp2 = 8'b01001111;
     end
     else if(scoreA == 4) begin
      disp2 = 8'b01100110;
    end
    else
     begin
       disp2 = 8'b00000000;
     end
     if (scoreB == 0) begin
       disp0 = 8'b00111111;
     end
     else if(scoreB == 1) begin
       disp0 = 8'b00000110;
     end
     else if(scoreB == 2) begin
       disp0 = 8'b01011011;
     end
     else if(scoreB == 3) begin
       disp0 = 8'b01001111;
     end
     else if(scoreB == 4) begin
      disp0 = 8'b01100110;
    end
    else
     begin
       disp0 = 8'b00000000;
     end
   end
  else begin
     
     led = 8'b00000000 ;
     disp1 = 8'b01000000;
     if (scoreA == 0) begin
       disp2 = 8'b00111111;
     end
     else if(scoreA == 1) begin
       disp2 = 8'b00000110;
 
     end
     else if(scoreA == 2) begin
       disp2 = 8'b01011011;

     end
     else if(scoreA == 3) begin
       disp2 = 8'b01001111;
     end
     else if(scoreA == 4) begin
      disp2 = 8'b01100110;
    end
    else
     begin
       disp2 = 8'b00000000;
     end

     if (scoreB == 0) begin
       disp0 = 8'b00111111;
     end
     else if(scoreB == 1) begin
       disp0 = 8'b00000110;
     end
     else if(scoreB == 2) begin
       disp0 = 8'b01011011;
     end
     else if(scoreB == 3) begin
       disp0 = 8'b01001111;
     end
     else if(scoreB == 4) begin
      disp0 = 8'b01100110;
    end
    else
     begin
       disp0 = 8'b00000000;
     end
   end
end
else begin
  disp3 = 8'b00000000;
  disp2 = 8'b00000000;
  disp1 = 8'b00000000;
  disp0 = 8'b00000000;
  led= 8'b00000000;
end
end

A_WIN:
begin
   disp3 = 8'b01110111;
   disp1 = 8'b01000000;
   disp2 = 8'b01100110;
   if (scoreB == 0)
   begin
     disp0 = 8'b00111111;
   end


   else if(scoreB == 1)
   begin
     disp0 = 8'b00000110;
   end


   else if(scoreB == 2)
   begin
     disp0 = 8'b01011011;
   end


   else if(scoreB == 3)
   begin
     disp0 = 8'b01001111;
   end
   else
   begin
       disp0 = 8'b00000000;
   end
  if (!(timer == 6'd50))
  begin
    led[7] = 1;
    led[6] = 0;
    led[5] = 1;
    led[4] = 0;
    led[3] = 1;
    led[2] = 0;
    led[1] = 1;
    led[0] = 0;
 
  end

  else if (!(timer1 == 6'd50))
   begin
       led[7] = 0;
       led[6] = 1;
       led[5] = 0;
       led[4] = 1;
       led[3] = 0;
       led[2] = 1;
       led[1] = 0;
       led[0] = 1;
   end
  else
   begin
    led = 8'b01010101;
   end

end

B_SHOOT:
begin
    
  disp3 = 8'b00000000;
  disp2 = 8'b00000000;
  led[0] = 1;
  led[7] = 0;
  led[3] = scoreB[1];
  led[2] = scoreB[0];
  led[1] = 0;
  led[6] = 0;
  led[5] = scoreA[1] ;
  led[4] = scoreA[0];


  if(X == 0)begin
    disp1 =8'b00111111;
  end
  else if(X == 1) begin
    disp1 = 8'b00000110;
  end
  else if(X == 2) begin
    disp1 = 8'b01011011;
  end
  else if(X == 3) begin
    disp1 = 8'b01001111;
  end
  else
  begin
      disp1 = 8'b00000000;
  end

  if(Y == 0)begin
    disp0 = 8'b00111111;
  end
  else if(Y == 1) begin
    disp0 = 8'b00000110;
  end
  else if(Y == 2) begin
    disp0 = 8'b01011011;
  end
  else if(Y == 3) begin
    disp0 = 8'b01001111;
  end
  else
  begin
      disp0 = 8'b00000000;
  end
end

B_SINK:
begin
  if(!(timer == 6'd50)) begin
    disp3 = 8'b00000000;
    if(Z) begin
      led = 8'b11111111;
      disp1 = 8'b01000000;
      if (scoreA == 0) begin
        disp2 = 8'b00111111;
      end
      else if(scoreA == 1) begin
        disp2 = 8'b00000110;
  
      end
      else if(scoreA == 2) begin
        disp2 = 8'b01011011;
      end
      else if(scoreA == 3) begin
        disp2 = 8'b01001111;
      end
      else if(scoreA == 4) begin
        disp2 = 8'b01100110;
      end
      else
      begin
        disp2 = 8'b00000000;
      end

      if (scoreB == 0) begin
        disp0 = 8'b00111111;
      end
      else if(scoreB == 1) begin
        disp0 = 8'b00000110;
      end
      else if(scoreB == 2) begin
        disp0 = 8'b01011011;
      end
      else if(scoreB == 3) begin
        disp0 = 8'b01001111;
      end
      else if(scoreB == 4) begin
        disp0 = 8'b01100110;
      end
      else
      begin
        disp0 = 8'b00000000;
      end

    end
    else begin
      led = 8'b00000000 ;
      disp1 = 8'b01000000;
      if (scoreA == 0) begin
        disp2 = 8'b00111111;
      end
      else if(scoreA == 1) begin
        disp2 = 8'b00000110;
  
      end
      else if(scoreA == 2) begin
        disp2 = 8'b01011011;
      end
      else if(scoreA == 3) begin
        disp2 = 8'b01001111;
      end
      else if(scoreA == 4) begin
        disp2 = 8'b01100110;
      end
      else
      begin
        disp2 = 8'b00000000;
      end
      if (scoreB == 0) begin
        disp0 = 8'b00111111;
      end
      else if(scoreB == 1) begin
        disp0 = 8'b00000110;
      end
      else if(scoreB == 2) begin
        disp0 = 8'b01011011;
      end
      else if(scoreB == 3) begin
        disp0 = 8'b01001111;
      end
      else if(scoreB == 4) begin
        disp0 = 8'b01100110;
      end
      else
      begin
        disp0 = 8'b00000000;
      end
    end
  end
  else begin
    disp3 = 8'b00000000;
    disp2 = 8'b00000000;
    disp1 = 8'b00000000;
    disp0 = 8'b00000000;
    led= 8'b00000000;
  end
     
end

B_WIN: begin
disp3 = 8'b01111100;
disp1 = 8'b01000000;
disp0 = 8'b01100110;
if (scoreA == 0)
begin
 disp2 = 8'b00111111;
end
else if(scoreA == 1)
begin
 disp2 = 8'b00000110;
end
else if(scoreA == 2)
begin
 disp2 = 8'b01011011;
end
else if(scoreA == 3)
begin
 disp2 = 8'b01001111;
end
else
begin
   disp2 = 8'b00000000;
end

if (!(timer == 6'd50))
begin

led[7] = 1;
led[6] = 0;
led[5] = 1;
led[4] = 0;
led[3] = 1;
led[2] = 0;
led[1] = 1;
led[0] = 0;

end


else if (!(timer1 == 6'd50))
begin


led[7] = 0;
led[6] = 1;
led[5] = 0;
led[4] = 1;
led[3] = 0;
led[2] = 1;
led[1] = 0;
led[0] = 1;

end
else
begin
   led = 8'b01010101;
end


end

default: begin
   disp0 = 8'b0;
   disp1 = 8'b0;
   disp2 = 8'b0;
   disp3 = 8'b0;
   led   = 8'b0;
end

endcase
end

endmodule
