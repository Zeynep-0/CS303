module top (
  input        clk    ,
  input  [3:0] sw     ,
  input  [3:0] btn    ,
  output [7:0] led    ,
  output [7:0] seven  ,
  output [3:0] segment
);




//newly made:
wire newclk;
wire btn1, btn3, btn2, btn0;
wire [7:0] disp0, disp1, disp2, disp3;
//wire rst;
assign rst= ~btn[2]; //captured posedge
//btn2
clk_divider clk_divided (.clk_in(clk), .divided_clk(newclk));
debouncer btn_3 (.clk(newclk), .rst(rst), .noisy_in(~btn[3]), .clean_out(btn3));

debouncer btn_1 (.clk(newclk), .rst(rst), .noisy_in(~btn[1]), .clean_out(btn1));
debouncer btn_0 (.clk(newclk), .rst(rst), .noisy_in(~btn[0]), .clean_out(btn0));
battleship game (.clk(newclk), .rst(rst), .start(btn1), .X({sw[3],sw[2]}), .Y({sw[1],sw[0]}), .pAb(btn3), .pBb(btn0), .disp0(disp0), .disp1(disp1), .disp2(disp2), .disp3(disp3), .led({led[7],led[6],led[5],led[4],led[3],led[2],led[1],led[0]}) );
ssd ssds(.clk(clk),.disp0(disp0),.disp1(disp1),.disp2(disp2),.disp3(disp3),.seven(seven),.segment(segment));
endmodule

