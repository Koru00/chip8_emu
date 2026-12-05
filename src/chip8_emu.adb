with Ada.Text_IO;
with Chip8.Types;
with Interfaces;
with Chip8;
with Chip8.Memory;

procedure Chip8_Emu is
   package U8_IO is new Ada.Text_IO.Modular_IO (Interfaces.Unsigned_8);
   package U16_IO is new Ada.Text_IO.Modular_IO (Interfaces.Unsigned_16);
   Mem : Chip8.Memory.Memory_Type;
   I   : Integer := 0;
begin
   Chip8.Memory.Initialize (Mem);
   Chip8.Memory.Load_ROM (Mem, "roms/tetris.rom");

   while I <= 10 loop
      U16_IO.Put
        (Item =>
           Interfaces.Unsigned_16
             (Chip8.Memory.Read_Word (Mem, Chip8.Types.Address (I))),
         Base => 16);
      Ada.Text_IO.New_Line;
      I := I + 2;
   end loop;
end Chip8_Emu;
