package body Chip8.Input is
   procedure Update_Keypad (CPU : in out CPU_Type) is
      
   begin
      for Key in Key_Index loop
         if GetAsyncKeyState (Key_Map (Key)) < 0 then
            Chip8.CPU.Set_Key (CPU, Key, True);
         else
            Chip8.CPU.Set_Key (CPU, Key, False);
         end if;
      end loop;
   end Update_Keypad;

   function Quit_Requested return Boolean is
      
   begin
      if GetAsyncKeyState (16#1B#) < 0 then
         return True;
      else
         return False;
      end if;
   end Quit_Requested;
end Chip8.Input;