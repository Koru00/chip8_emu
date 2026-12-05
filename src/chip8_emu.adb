with Ada.Text_IO;
with Interfaces;
with Chip8;
with Chip8.Types;   use Chip8.Types;
with Chip8.Memory;  use Chip8.Memory;
with Chip8.Display; use Chip8.Display;

procedure Chip8_Emu is
   Mem       : Chip8.Memory.Memory_Type;
   Disp      : Display_Type;
   Char      : Byte_Array (0 .. 4);
   Collision : Boolean;
begin
   Chip8.Memory.Initialize (Mem);

   Char (0) :=
     Chip8.Memory.Read_Byte (Mem => Mem, Addr => Fontset_Start_Address + 10 * 5);
   Char (1) :=
     Chip8.Memory.Read_Byte (Mem => Mem, Addr => Fontset_Start_Address + 1 + 10 * 5);
   Char (2) :=
     Chip8.Memory.Read_Byte (Mem => Mem, Addr => Fontset_Start_Address + 2 + 10 * 5);
   Char (3) :=
     Chip8.Memory.Read_Byte (Mem => Mem, Addr => Fontset_Start_Address + 3 + 10 * 5);
   Char (4) :=
     Chip8.Memory.Read_Byte (Mem => Mem, Addr => Fontset_Start_Address + 4 + 10 * 5);

   Clear (Disp);
   Draw_Sprite
     (Disp        => Disp,
      X           => 16#0A#,
      Y           => 16#05#,
      Sprite_Data => Char,
      Collision   => Collision);
   Render (Disp);
end Chip8_Emu;
