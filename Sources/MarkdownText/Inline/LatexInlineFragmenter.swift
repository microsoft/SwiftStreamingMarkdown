//
//  Copyright (c) Microsoft Corporation. All rights reserved.
//  Licensed under the MIT License. See LICENSE in the project root for license information.
//

import Foundation

enum LatexInlineFragmenter {
  static func split(_ latex: String) -> [String] {
    let characters = Array(latex)
    var braceDepth = 0
    var groupDepth = 0
    var fragments: [String] = []
    var current = ""
    // Guards against splitting a leading unary sign such as `\( +v \)`.
    var hasLeftOperand = false
    var index = 0

    while index < characters.count {
      let character = characters[index]
      if character == "\\" {
        current.append(character)
        index += 1
        guard index < characters.count else { break }
        if characters[index].isLetter {
          var command = "\\"
          while index < characters.count && characters[index].isLetter {
            command.append(characters[index])
            current.append(characters[index])
            index += 1
          }
          if braceDepth == 0 && groupDepth == 0 && isBreakCommand(String(command.dropFirst())) {
            fragments.append(current.trimmingCharacters(in: .whitespaces))
            current = ""
            hasLeftOperand = false
            // Keep a trailing operator (e.g. `\cdots +`) with the previous fragment.
            var lookahead = index
            while lookahead < characters.count && characters[lookahead] == " " {
              lookahead += 1
            }
            if lookahead < characters.count,
               characters[lookahead] == "+" || characters[lookahead] == "-" || characters[lookahead] == "=" {
              fragments[fragments.count - 1].append(" \(characters[lookahead])")
              index = lookahead + 1
            }
          } else {
            hasLeftOperand = true
          }
        } else {
          current.append(characters[index])
          hasLeftOperand = true
          index += 1
        }
        continue
      }

      switch character {
      case "{":
        braceDepth += 1
        hasLeftOperand = false
        current.append(character)
      case "(", "[":
        groupDepth += 1
        hasLeftOperand = false
        current.append(character)
      case "}":
        braceDepth = max(0, braceDepth - 1)
        hasLeftOperand = true
        current.append(character)
      case ")", "]":
        groupDepth = max(0, groupDepth - 1)
        hasLeftOperand = true
        current.append(character)
      case "=", "+", "-":
        current.append(character)
        if braceDepth == 0 && groupDepth == 0 && hasLeftOperand {
          fragments.append(current.trimmingCharacters(in: .whitespaces))
          current = ""
          hasLeftOperand = false
        }
      default:
        current.append(character)
        if !character.isWhitespace {
          hasLeftOperand = true
        }
      }
      index += 1
    }

    let trailing = current.trimmingCharacters(in: .whitespaces)
    if !trailing.isEmpty {
      fragments.append(trailing)
    }
    let result = fragments.filter { !$0.isEmpty }
    return result.isEmpty ? [latex] : result
  }

  private static func isBreakCommand(_ command: String) -> Bool {
    switch command {
    case "cdots", "ldots", "dots", "pm", "mp", "times", "div", "cdot",
         "leq", "le", "geq", "ge", "neq", "approx", "equiv", "sim",
         "propto", "to", "rightarrow", "Rightarrow", "in", "notin":
      return true
    default:
      return false
    }
  }
}
