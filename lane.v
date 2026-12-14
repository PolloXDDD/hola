// OMEGA INFINITY: physical digital propagation measurement candidate.
// This is NOT a transistor-level disconnect and does not demonstrate retrocausality.
module lane(
 input wire clk, reset_n, input wire [2:0] enable_in,
 input wire vs_in, hs_in, de_in,
 input wire [7:0] r_in,g_in,b_in,
 output reg vs_out,hs_out,de_out,
 output reg [7:0] r_out,g_out,b_out,
 output wire clk_o, output wire [2:0] led
);
 assign clk_o=clk;
 assign led=3'b000;
 reg [2:0] sw_meta,sw;
 reg [9:0] tick;
 reg launch, mode;
 (* keep = "true" *) wire [64:0] a;
 (* keep = "true" *) wire [2:0] b;
 assign a[0]=launch;
 assign b[0]=launch & mode;
 genvar i,j;
 generate
 for(i=0;i<64;i=i+1) begin: long_path
   lcell cell_a (.in(a[i]),.out(a[i+1]));
 end
 for(j=0;j<2;j=j+1) begin: short_path
   lcell cell_b (.in(b[j]),.out(b[j+1]));
 end
 endgenerate
 (* keep = "true" *) wire final_y;
 assign final_y=a[64] & ~b[2];
 wire [31:0] taps;
 generate for(i=0;i<32;i=i+1) begin: tap_map
   assign taps[i]=a[2*i+2];
 end endgenerate
 // Intentional transient sampling. Never use the samples as clocks or resets.
 (* preserve = "true" *) reg [31:0] early, late, settled;
 reg [2:0] me,ml,ms;
 reg [31:0] show_e,show_l,show_s;
 reg [2:0] show_me,show_ml,show_ms;
 reg vs_prev,de_prev;
 reg [11:0] x,y;
 always @(negedge clk or negedge reset_n) begin
   if(!reset_n) begin early<=0; me<=0; end
   else if(tick==10'd3) begin early<=taps; me<={mode,b[2],final_y}; end
 end
 always @(posedge clk or negedge reset_n) begin
   if(!reset_n) begin
     tick<=0; launch<=0; mode<=0; sw_meta<=0; sw<=0;
     late<=0; settled<=0; ml<=0; ms<=0;
     show_e<=0;show_l<=0;show_s<=0;show_me<=0;show_ml<=0;show_ms<=0;
     vs_prev<=0;de_prev<=0;x<=0;y<=0;
     vs_out<=0;hs_out<=0;de_out<=0;r_out<=0;g_out<=0;b_out<=0;
   end else begin
     sw_meta<=enable_in; sw<=sw_meta;
     tick<=tick+1'b1;
     if(tick==0) mode<=sw[0];
     if(tick==2) launch<=1;
     if(tick==3) begin late<=taps; ml<={mode,b[2],final_y}; end
     if(tick==15) begin settled<=taps; ms<={mode,b[2],final_y}; end
     if(tick==16) launch<=0;
     vs_prev<=vs_in;de_prev<=de_in;
     if(vs_in && !vs_prev) begin
       y<=0; show_e<=early;show_l<=late;show_s<=settled;
       show_me<=me;show_ml<=ml;show_ms<=ms;
     end else if(!de_in && de_prev) y<=y+1'b1;
     if(de_in) begin if(!de_prev) x<=1; else x<=x+1'b1; end
     else x<=0;
     vs_out<=vs_in;hs_out<=hs_in;de_out<=de_in;
     if(!de_in) begin r_out<=0;g_out<=0;b_out<=0; end
     else if(y<180) begin r_out<=0;g_out<=show_e[x[9:5]] && x<1024 ? 8'hff:8'h20;b_out<=0; 
       if(x>=1024) begin r_out<=show_me[2]?8'hff:0;g_out<=show_me[1]?8'hff:0;b_out<=show_me[0]?8'hff:0;end
     end else if(y<360) begin r_out<=0;g_out<=show_l[x[9:5]] && x<1024 ? 8'hff:8'h20;b_out<=0;
       if(x>=1024) begin r_out<=show_ml[2]?8'hff:0;g_out<=show_ml[1]?8'hff:0;b_out<=show_ml[0]?8'hff:0;end
     end else if(y<540) begin r_out<=0;g_out<=show_s[x[9:5]] && x<1024 ? 8'hff:8'h20;b_out<=0;
       if(x>=1024) begin r_out<=show_ms[2]?8'hff:0;g_out<=show_ms[1]?8'hff:0;b_out<=show_ms[0]?8'hff:0;end
     end else begin r_out<=r_in;g_out<=g_in;b_out<=b_in; end
     // Thin separators distinguish each tap.
     if(de_in && y<540 && x<1024 && x[4:0]==0) begin r_out<=0;g_out<=0;b_out<=0;end
   end
 end
endmodule
