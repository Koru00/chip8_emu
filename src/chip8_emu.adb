with Ada.Command_Line;
with Ada.Real_Time; use Ada.Real_Time;
with Ada.Text_IO;
with Chip8.Input;
with Interfaces;
with Chip8;
with Chip8.Types;
with Chip8.Memory;
with Chip8.Display;
with Chip8.CPU;

procedure Chip8_Emu is
   Mem  : Chip8.Memory.Memory_Type;
   Disp : Chip8.Display.Display_Type;
   CPU  : Chip8.CPU.CPU_Type;

   Frame_Period : constant Ada.Real_Time.Time_Span := Ada.Real_Time.Milliseconds (16);
   Next_Frame   : Time;
begin
   if Ada.Command_Line.Argument_Count < 1 then
      Ada.Text_IO.Put_Line ("Usage: chip8_emu <path_to_rom.ch8>");
      return;
   end if;

   Chip8.Memory.Initialize (Mem);
   Chip8.CPU.Initialize (CPU);
   Chip8.Display.Clear (Disp);

   Chip8.Memory.Load_ROM (Mem, Ada.Command_Line.Argument (1));

   Next_Frame := Clock + Frame_Period;

   while True loop
      if (Chip8.Input.Quit_Requested) then
         exit;
      end if;

      Chip8.Input.Update_Keypad (CPU);

      for Cycle in 1 .. 15 loop
         Chip8.CPU.Step (CPU, Mem, Disp);
      end loop;

      Chip8.CPU.Update_Timers (CPU);
      Chip8.Display.Render (Disp);
      delay until Next_Frame;
      Next_Frame := Next_Frame + Frame_Period;
   end loop;

end Chip8_Emu;
