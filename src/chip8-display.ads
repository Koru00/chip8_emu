with Chip8.Types; use Chip8.Types;

package Chip8.Display is
   type Display_Type is private;

   procedure Clear (Disp : out Display_Type);
   procedure Draw_Sprite
     (Disp        : in out Display_Type;
      X           : Byte;
      Y           : Byte;
      Sprite_Data : Byte_Array;
      Collision   : out Boolean);
   procedure Render (Disp : in out Display_Type);
private
   type Pixel_Matrix is array (Y_Coord, X_Coord) of Boolean;
   type Display_Type is record
      Pixels : Pixel_Matrix;
      Needs_Redraw : Boolean;
   end record;
end Chip8.Display;
