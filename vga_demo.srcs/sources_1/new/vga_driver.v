`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/11/2025 07:04:06 PM
// Design Name: 
// Module Name: vga_driver
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module vga_driver(
	//internal clock
	input sys_clk,

	//VGA outputs
    output wire red,
    output wire green,
    output wire blue,
    output hsync,
    output vsync,

	//controller inputs
	input left,
	input down,
	input up,
	input right,
	input reset
    );

	localparam col_size = 480;
	localparam row_size = 440;	//discounted to speed up our framerate

	wire clk;
	assign clk = sys_clk;

	reg [9:0] indexX = 10'b0;	//640 columns
	reg [9:0] indexY = 10'b0;	//480 rows
	wire endOfRow;
	wire endOfCol;
	assign endOfRow = (indexX == row_size + 5);	//max columns
	assign endOfCol = (indexY == col_size + 4);

	//increment column index until the end of the row, then reset and
	//increment row index
	always @(posedge clk) begin
		if (endOfRow) begin
			indexX <= 0;
			if (endOfCol)
				indexY <= 0;
			else
				indexY <= indexY + 1;
		end else
			indexX <= indexX + 1;
	end


	reg hs;
	reg vs;
	assign hsync = hs;
	assign vsync = vs;

	always @(posedge clk) begin
		hs <= ~(indexX > row_size);
		vs <= ~(indexY > col_size);
	end

	//ball parameters
	reg [9:0] width = 10'd5;
	reg [9:0] height = 10'd10;
	reg [9:0] x_pos = 10'd50;
	reg [9:0] y_pos = 10'd100;
	wire [9:0] x_diff;
	wire [9:0] y_diff;
	wire on_ball;
	assign x_diff = x_pos > indexX ? x_pos-indexX : indexX-x_pos;
	assign y_diff = y_pos > indexY ? y_pos-indexY : indexY-y_pos;
	assign on_ball = (x_diff < width) && (y_diff < height);

	//item parameters
	localparam i_width = 10'd5;
	localparam i_height = 10'd10;
	//reg [9:0] i_x_pos = 10'd100;
	//reg [9:0] i_x_pos = 10'd400;
	reg [9:0] i_x_pos = 10'd250;
	//reg [9:0] i_y_pos = 10'd50;
	//reg [9:0] i_y_pos = 10'd430;
	reg [9:0] i_y_pos = 10'd250;
	wire i_on_ball;
	wire [9:0] i_x_dist;
	wire [9:0] i_y_dist;
	assign i_x_dist = i_x_pos > x_pos ? i_x_pos-x_pos : x_pos-i_x_pos;
	assign i_y_dist = i_y_pos > y_pos ? i_y_pos-y_pos : y_pos-i_y_pos;
	assign i_on_ball = (i_x_dist < width+i_width) && (i_y_dist < height+i_height);
	reg [9:0] x_rand;
	reg [9:0] y_rand;
	wire on_item;
	wire [9:0] i_x_diff;
	wire [9:0] i_y_diff;
	assign i_x_diff = i_x_pos > indexX ? i_x_pos-indexX : indexX-i_x_pos;
	assign i_y_diff = i_y_pos > indexY ? i_y_pos-indexY : indexY-i_y_pos;
	assign on_item = (i_x_diff < i_width) && (i_y_diff < i_height);

	always @(posedge clk) begin
		x_rand <= (x_rand+11) % (400-100);
		y_rand <= (y_rand+43) % (430-50);
	end

	always @(posedge vsync or posedge reset) begin
		if (reset) begin
			width <= 10'd5;
			height <= 10'd10;
		end else if (i_on_ball) begin
			i_x_pos <= x_rand + 100;
			i_y_pos <= y_rand + 50;
			width <= width + 5*1;
			height <= height + 5*2;
		end
	end

	//game parameters
	wire go_left;
	wire go_down;
	wire go_up;
	wire go_right;
	assign go_left = ~left;
	assign go_down = ~down;
	assign go_up = ~up;
	assign go_right = ~right;

	always @(posedge vsync) begin
		if (go_right)
			if (x_pos == row_size-width)
				x_pos <= x_pos;
			else
				x_pos <= x_pos + 1;
		else if (go_left)
			if (x_pos == width)
				x_pos <= x_pos;
			else
				x_pos <= x_pos - 1;

		if (go_up)
			if (y_pos == col_size-height)
				y_pos <= y_pos;
			else
				y_pos <= y_pos + 3;
		else if (go_down)
			if (y_pos == height)
				y_pos <= y_pos;
			else
				y_pos <= y_pos - 3;
	end

	//border
	wire border;
	assign border = (indexX < 90) || (indexY < 30) || (indexX > row_size-10) || (indexY > col_size-3);

	//output
	reg color_out;
	always @(posedge clk)
		color_out <= on_ball || border;

	assign red = color_out;
	assign blue = color_out || on_item;
	assign green = color_out;
endmodule
