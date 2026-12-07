with Ada.Numerics;
with Ada.Numerics.Discrete_Random;
with Chip8.CPU;
with Interfaces;

package body Chip8.CPU is
   package Random_Byte is new Ada.Numerics.Discrete_Random (Byte);
   Gen : Random_Byte.Generator;

   procedure Initialize (CPU : out CPU_Type) is

   begin
      CPU.V := (others => 0);
      CPU.SP := 0;
      CPU.Stack := (others => 0);
      CPU.Delay_Timer := 0;
      CPU.Sound_Timer := 0;
      CPU.Keypad := (others => False);
      CPU.PC := Chip8.CPU.Program_Start_Address;

      Random_Byte.Reset (Gen);
   end Initialize;

   procedure Step
     (CPU  : in out CPU_Type;
      Mem  : in out Memory_Type;
      Disp : in out Display_Type)
   is
      Opcode   : Word;
      Category : Word;
      X        : Register_Index;
      Y        : Register_Index;
      N        : Byte;
      NN       : Byte;
      NNN      : Address;

      VF : Byte;
   begin
      Opcode := Chip8.Memory.Read_Word (Mem, CPU.PC);
      CPU.PC := CPU.PC + 2;

      Category :=
        Word (Interfaces.Shift_Right (Interfaces.Unsigned_16 (Opcode), 12));
      X :=
        Register_Index
          (Interfaces.Shift_Right
             (Interfaces.Unsigned_16 (Opcode and 16#0F00#), 8));
      Y :=
        Register_Index
          (Interfaces.Shift_Right
             (Interfaces.Unsigned_16 (Opcode and 16#00F0#), 4));
      N := Byte (Opcode and 16#000F#);
      NN := Byte (Opcode and 16#00FF#);
      NNN := Address (Opcode and 16#0FFF#);

      case Category is
         when 16#0#  =>
            -- System control
            case Opcode is
               when 16#00E0# =>
                  -- CLS
                  Chip8.Display.Clear (Disp);

               when 16#00EE# =>
                  -- RET
                  if (CPU.SP = 0) then
                     raise Stack_Underflow_Error;
                  end if;

                  CPU.SP := CPU.SP - 1;
                  CPU.PC := CPU.Stack (Stack_Index (CPU.SP));

               when others   =>
                  raise Unknow_Opcode_Error;
            end case;

         when 16#1#  =>
            -- JP addr
            CPU.PC := NNN;

         when 16#2#  =>
            -- CALL addr
            if (CPU.SP = 16) then
               raise Stack_Overflow_Error;
            end if;
            CPU.Stack (Stack_Index (CPU.SP)) := CPU.PC;
            CPU.SP := CPU.SP + 1;
            CPU.PC := NNN;

         when 16#3#  =>
            -- SE Vx, byte
            if (CPU.V (X) = NN) then
               CPU.PC := CPU.PC + 2;
            end if;

         when 16#4#  =>
            -- SNE Vx, byte
            if (CPU.V (X) /= NN) then
               CPU.PC := CPU.PC + 2;
            end if;

         when 16#5#  =>
            -- SE Vx, Vy
            if (N = 0) then
               if (CPU.V (X) = CPU.V (Y)) then
                  CPU.PC := CPU.PC + 2;
               end if;
            else
               raise Unknow_Opcode_Error;
            end if;

         when 16#6#  =>
            -- LD Vx, byte
            CPU.V (X) := NN;

         when 16#7#  =>
            -- ADD Vx, byte
            CPU.V (X) := CPU.V (X) + NN;

         when 16#8#  =>
            -- Aritmetic and logic operation
            case N is
               when 16#0# =>
                  -- LD Vx, Vy
                  CPU.V (X) := CPU.V (Y);

               when 16#1# =>
                  -- OR Vx, Vy
                  CPU.V (X) := CPU.V (X) or CPU.V (Y);

               when 16#2# =>
                  -- AND Vx, Vy
                  CPU.V (X) := CPU.V (X) and CPU.V (Y);

               when 16#3# =>
                  -- XOR Vx, Vy
                  CPU.V (X) := CPU.V (X) xor CPU.V (Y);

               when 16#4# =>
                  -- ADD Vx, Vy
                  declare
                     Sum : Word;
                  begin
                     Sum := Word (CPU.V (X)) + Word (CPU.V (Y));
                     CPU.V (X) := Chip8.Types.Byte (Sum and 16#00FF#);
                     if (Sum > 255) then
                        CPU.V (16#F#) := 1;
                     else
                        CPU.V (16#F#) := 0;
                     end if;
                  end;

               when 16#5# =>
                  -- SUB Vx, Vy
                  if (CPU.V (X) >= CPU.V (Y)) then
                     VF := 1;
                  else
                     VF := 0;
                  end if;

                  CPU.V (X) := CPU.V (X) - CPU.V (Y);
                  CPU.V (16#F#) := VF;

               when 16#6# =>
                  -- SHR Vx
                  VF := CPU.V (X) and 1;
                  CPU.V (X) :=
                    Byte
                      (Interfaces.Shift_Right
                         (Interfaces.Unsigned_8 (CPU.V (X)), 1));
                  CPU.V (16#F#) := VF;

               when 16#7# =>
                  -- SUBN Vx, Vy
                  if (CPU.V (Y) >= CPU.V (X)) then
                     VF := 1;
                  else
                     VF := 0;
                  end if;

                  CPU.V (X) := CPU.V (Y) - CPU.V (X);
                  CPU.V (16#F#) := VF;

               when 16#E# =>
                  -- SHL Vx
                  VF :=
                    Byte
                      (Interfaces.Shift_Right
                         (Interfaces.Unsigned_8 (CPU.V (X)), 7));
                  CPU.V (X) :=
                    Byte
                      (Interfaces.Shift_Left
                         (Interfaces.Unsigned_8 (CPU.V (X)), 1));
                  CPU.V (16#F#) := VF;
               
               when others =>
                  raise Unknow_Opcode_Error;
            end case;

         when 16#9#  =>
            -- SNE Vx, Vy
            if (CPU.V (X) /= CPU.V (Y)) then
               CPU.PC := CPU.PC + 2;
            end if;

         when 16#A#  =>
            -- LD I, addr
            CPU.I := NNN;

         when 16#B#  =>
            -- JP V0, addr
            CPU.PC := Address ((Word (NNN) + Word (CPU.V (0))) and 16#0FFF#);

         when 16#C#  =>
            -- RND Vx, byte
            CPU.V (X) := Random_Byte.Random (Gen) and NN;

         when 16#D#  =>
            -- DRW Vx, Vy, nibble
            if N > 0 then
               declare
                  Sprite    : Byte_Array (0 .. Natural (N) - 1);
                  Collision : Boolean;
               begin
                  for Offset in Sprite'Range loop
                     Sprite (Natural (Offset)) :=
                       Chip8.Memory.Read_Byte (Mem, CPU.I + Address (Offset));
                  end loop;

                  Chip8.Display.Draw_Sprite
                    (Disp, CPU.V (X), CPU.V (Y), Sprite, Collision);
                  if Collision then
                     CPU.V (16#F#) := 1;
                  else
                     CPU.V (16#F#) := 0;
                  end if;
               end;
            end if;

         when 16#E#  =>
            case NN is
               when 16#9E# =>
                  -- SKP Vx
                  declare
                     Key : Key_Index := Key_Index (CPU.V (X) and 16#0F#);
                  begin
                     if (CPU.Keypad (Key)) then
                        CPU.PC := CPU.PC + 2;
                     end if;
                  end;

               when 16#A1# =>
                  -- SKNP Vx
                  declare
                     Key : Key_Index := Key_Index (CPU.V (X) and 16#0F#);
                  begin
                     if (not CPU.Keypad (Key)) then
                        CPU.PC := CPU.PC + 2;
                     end if;
                  end;

               when others =>
                  raise Unknow_Opcode_Error;
            end case;

         when 16#F#  =>
            case NN is
               when 16#07# =>
                  -- LD Vx, DT
                  CPU.V (X) := CPU.Delay_Timer;
               
               when 16#0A# =>
                  -- LD Vx, K
                  for Key in Key_Index loop
                     if CPU.Keypad (Key) then
                        CPU.V (X) := Byte (Key);
                        exit;
                     end if;
                  end loop;

                  CPU.PC := CPU.PC - 2;
               
               when 16#15# =>
                  -- LD DT, Vx
                  CPU.Delay_Timer := CPU.V (X);
               
               when 16#18# =>
                  -- LD ST, Vx
                  CPU.Sound_Timer := CPU.V (X);
               
               when 16#1E# =>
                  -- ADD I, Vx
                  CPU.I := Chip8.Types.Address (Word (CPU.I) + Word (CPU.V (X)) and 16#0FFF#);

               when 16#29# =>
                  -- LD F, Vx
                  CPU.I := Chip8.Memory.Fontset_Start_Address + Address (CPU.V (X) and 16#0F#) * 5;

               when 16#33# =>
                  -- LD B, Vx
                  Write_Byte (Mem, CPU.I, CPU.V (X) / 100); 
                  Write_Byte (Mem, CPU.I + 1, (CPU.V (X) / 10) mod 10); 
                  Write_Byte (Mem, CPU.I + 2, CPU.V (X) mod 10); 

               when 16#55# =>
                  -- LD [I], Vx
                  for Reg in 0 .. X loop
                     Write_Byte (Mem, CPU.I + Address (Reg), CPU.V (Reg));
                  end loop;
               
               when 16#65# =>
                  -- LD Vx, [I]
                  for Reg in 0 .. X loop
                     CPU.V (Reg) := Chip8.Memory.Read_Byte(Mem, CPU.I + Address (Reg));
                  end loop;
               
               when others =>
                  raise Unknow_Opcode_Error;
            end case;

         when others =>
            raise Unknow_Opcode_Error;
      end case;
   end Step;

   procedure Update_Timers (CPU : in out CPU_Type) is
   begin
      CPU.Delay_Timer := CPU.Delay_Timer + 1;
      CPU.Sound_Timer := CPU.Sound_Timer + 1;
   end Update_Timers;

   procedure Set_Key
     (CPU : in out CPU_Type; Key : Key_Index; Pressed : Boolean) is
   begin
      CPU.Keypad (Key) := Pressed;
   end Set_Key;
end Chip8.CPU;
