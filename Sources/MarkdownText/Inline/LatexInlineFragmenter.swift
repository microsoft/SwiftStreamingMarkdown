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
    var delimiterDepth = 0
    var environmentDepth = 0
    var escapedBraceDepth = 0
    var fragments: [String] = []
    var current = ""
    // Guards against splitting a leading unary sign such as `\( +v \)`.
    var hasLeftOperand = false
    var index = 0

    func isTopLevel() -> Bool {
      braceDepth == 0
        && groupDepth == 0
        && delimiterDepth == 0
        && environmentDepth == 0
        && escapedBraceDepth == 0
    }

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
          let name = String(command.dropFirst())
          switch name {
          case "left":
            delimiterDepth += 1
            hasLeftOperand = false
          case "right":
            delimiterDepth = max(0, delimiterDepth - 1)
            hasLeftOperand = true
          case "begin":
            environmentDepth += 1
            hasLeftOperand = false
          case "end":
            environmentDepth = max(0, environmentDepth - 1)
            hasLeftOperand = true
          default:
            if isTopLevel() && isBreakCommand(name) && (hasLeftOperand || isEllipsisCommand(name)) {
              appendTrailingScripts(characters, index: &index, to: &current)
              fragments.append(current.trimmingCharacters(in: .whitespaces))
              current = ""
              hasLeftOperand = false
              if isEllipsisCommand(name) {
                appendTrailingOperator(characters, index: &index, to: &fragments)
              }
            } else {
              hasLeftOperand = true
            }
          }
        } else {
          let escaped = characters[index]
          current.append(escaped)
          index += 1
          switch escaped {
          case "{":
            if delimiterDepth == 0 {
              escapedBraceDepth += 1
            }
            hasLeftOperand = false
          case "}":
            if delimiterDepth == 0 {
              escapedBraceDepth = max(0, escapedBraceDepth - 1)
            }
            hasLeftOperand = true
          default:
            hasLeftOperand = true
          }
        }
        continue
      }

      switch character {
      case "{":
        braceDepth += 1
        hasLeftOperand = false
        current.append(character)
        index += 1
      case "(", "[":
        groupDepth += 1
        hasLeftOperand = false
        current.append(character)
        index += 1
      case "}", ")", "]":
        if character == "}" {
          braceDepth = max(0, braceDepth - 1)
        } else {
          groupDepth = max(0, groupDepth - 1)
        }
        hasLeftOperand = true
        current.append(character)
        index += 1
      case "^", "_":
        appendScriptArgument(characters, index: &index, to: &current)
        hasLeftOperand = true
      case "=", "+", "-":
        current.append(character)
        index += 1
        if isTopLevel() && hasLeftOperand {
          appendTrailingScripts(characters, index: &index, to: &current)
          fragments.append(current.trimmingCharacters(in: .whitespaces))
          current = ""
          hasLeftOperand = false
        }
      default:
        current.append(character)
        if !character.isWhitespace {
          hasLeftOperand = true
        }
        index += 1
      }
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

  private static func isEllipsisCommand(_ command: String) -> Bool {
    switch command {
    case "cdots", "ldots", "dots":
      return true
    default:
      return false
    }
  }

  private static func appendTrailingScripts(
    _ characters: [Character],
    index: inout Int,
    to current: inout String
  ) {
    var lookahead = index
    while lookahead < characters.count && characters[lookahead].isWhitespace {
      lookahead += 1
    }
    guard lookahead < characters.count,
          characters[lookahead] == "^" || characters[lookahead] == "_" else {
      return
    }
    while index < lookahead {
      current.append(characters[index])
      index += 1
    }
    while index < characters.count,
          characters[index] == "^" || characters[index] == "_" {
      appendScriptArgument(characters, index: &index, to: &current)
    }
  }

  private static func appendTrailingOperator(
    _ characters: [Character],
    index: inout Int,
    to fragments: inout [String]
  ) {
    var lookahead = index
    while lookahead < characters.count && characters[lookahead].isWhitespace {
      lookahead += 1
    }
    guard lookahead < characters.count,
          characters[lookahead] == "+" || characters[lookahead] == "-" || characters[lookahead] == "=",
          !fragments.isEmpty else {
      return
    }
    fragments[fragments.count - 1].append(" \(characters[lookahead])")
    index = lookahead + 1
  }

  private static func appendScriptArgument(
    _ characters: [Character],
    index: inout Int,
    to current: inout String
  ) {
    current.append(characters[index])
    index += 1
    var lookahead = index
    while lookahead < characters.count && characters[lookahead].isWhitespace {
      lookahead += 1
    }
    while index < lookahead {
      current.append(characters[index])
      index += 1
    }
    guard index < characters.count else {
      return
    }
    if characters[index] == "{" {
      var depth = 0
      repeat {
        let character = characters[index]
        current.append(character)
        if character == "{" {
          depth += 1
        } else if character == "}" {
          depth -= 1
        }
        index += 1
      } while index < characters.count && depth > 0
    } else if characters[index] == "\\" {
      let start = index
      index += 1
      if index < characters.count && characters[index].isLetter {
        while index < characters.count && characters[index].isLetter {
          index += 1
        }
      } else if index < characters.count {
        index += 1
      }
      current.append(contentsOf: characters[start..<index])
    } else {
      current.append(characters[index])
      index += 1
    }
  }
}
