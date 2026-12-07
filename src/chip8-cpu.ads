with Chip8.Types;   use Chip8.Types;
with Chip8.Memory;  use Chip8.Memory;
with Chip8.Display; use Chip8.Display;

package Chip8.CPU is
   Unknow_Opcode_Error   : exception;
   Stack_Underflow_Error : exception;
   Stack_Overflow_Error : exception;

   Program_Start_Address : Address := 16#200#;

   type CPU_Type is private;

   procedure Initialize (CPU : out CPU_Type);
   procedure Step
     (CPU  : in out CPU_Type;
      Mem  : in out Memory_Type;
      Disp : in out Display_Type);
   procedure Update_Timers (CPU : in out CPU_Type);
   procedure Set_Key
     (CPU : in out CPU_Type; Key : Key_Index; Pressed : Boolean);
private
   type Register_Array is array (Register_Index) of Byte;
   type Stack_Array is array (Stack_Index) of Address;
   type Keypad_Array is array (Key_Index range 16#0# .. 16#F#) of Boolean;

   type CPU_Type is record
      V           : Register_Array := (others => 0);
      I           : Address := 0;
      PC          : Address := Program_Start_Address;
      Stack       : Stack_Array := (others => 0);
      SP          : Natural range 0 .. 16 := 0;
      Delay_Timer : Byte := 0;
      Sound_Timer : Byte := 0;
      Keypad      : Keypad_Array := (others => False);
   end record;
end Chip8.CPU;
