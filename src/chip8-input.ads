with Interfaces.C; use Interfaces.C;
with Chip8.Types;  use Chip8.Types;
with Chip8.CPU; use Chip8.CPU;

package Chip8.Input is
   procedure Update_Keypad (CPU : in out CPU_Type);

   function Quit_Requested return Boolean;
private
   function GetAsyncKeyState (vKey : int) return short;
   pragma Import (Stdcall, GetAsyncKeyState, "GetAsyncKeyState");

   type Key_Mapping_Array is array (Key_Index) of Interfaces.C.int;
   Key_Map : constant Key_Mapping_Array :=
     (-- row 1
      16#1# => Interfaces.C.int (Character'Pos ('1')),
      16#2# => Interfaces.C.int (Character'Pos ('2')),
      16#3# => Interfaces.C.int (Character'Pos ('3')),
      16#C# => Interfaces.C.int (Character'Pos ('4')),
      -- row 2
      16#4# => Interfaces.C.int (Character'Pos ('Q')),
      16#5# => Interfaces.C.int (Character'Pos ('W')),
      16#6# => Interfaces.C.int (Character'Pos ('E')),
      16#D# => Interfaces.C.int (Character'Pos ('R')),
      -- row 3
      16#7# => Interfaces.C.int (Character'Pos ('A')),
      16#8# => Interfaces.C.int (Character'Pos ('S')),
      16#9# => Interfaces.C.int (Character'Pos ('D')),
      16#E# => Interfaces.C.int (Character'Pos ('F')),
      -- row 4
      16#A# => Interfaces.C.int (Character'Pos ('Z')),
      16#0# => Interfaces.C.int (Character'Pos ('X')),
      16#B# => Interfaces.C.int (Character'Pos ('C')),
      16#F# => Interfaces.C.int (Character'Pos ('V')));
end Chip8.Input;
