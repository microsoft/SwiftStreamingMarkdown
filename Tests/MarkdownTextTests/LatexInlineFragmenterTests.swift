//
//  Copyright (c) Microsoft Corporation. All rights reserved.
//  Licensed under the MIT License. See LICENSE in the project root for license information.
//

import Foundation
@testable import SwiftStreamingMarkdown
import XCTest

final class LatexInlineFragmenterTests: XCTestCase {

  func testSplitsAtTopLevelOperatorsAndKeepsOperatorOnPreviousFragment() {
    let latex = #"(a + b)^n = \sum_{k=0}^{n} \binom{n}{k} a^{n-k} b^k = a^n + n a^{n-1} b + \cdots + b^n"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [
      #"(a + b)^n ="#,
      #"\sum_{k=0}^{n} \binom{n}{k} a^{n-k} b^k ="#,
      #"a^n +"#,
      #"n a^{n-1} b +"#,
      #"\cdots +"#,
      #"b^n"#
    ])
  }

  func testSplitsAtTopLevelCommandBreakpoints() {
    let latex = #"\prod_{i=1}^{n} \frac{\alpha_i}{\delta_i} \cdot \frac{x_i^2}{z_i^4} \cdot \sum_{j=0}^{m} \binom{m}{j}"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [
      #"\prod_{i=1}^{n} \frac{\alpha_i}{\delta_i} \cdot"#,
      #"\frac{x_i^2}{z_i^4} \cdot"#,
      #"\sum_{j=0}^{m} \binom{m}{j}"#
    ])
  }

  func testDoesNotSplitInsideBracesOrGroups() {
    let latex = #"\left(1 + \frac{a - b}{c + d} + e\right) = f"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [
      #"\left(1 + \frac{a - b}{c + d} + e\right) ="#,
      #"f"#
    ])
  }

  func testDoesNotSplitAtUnarySign() {
    XCTAssertEqual(LatexInlineFragmenter.split(#"+v"#), [#"+v"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"-v"#), [#"-v"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"\pm v"#), [#"\pm v"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"\mp v"#), [#"\mp v"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"x \pm y"#), [#"x \pm"#, #"y"#])
  }

  func testKeepsScriptsWithPrecedingOperator() {
    XCTAssertEqual(LatexInlineFragmenter.split(#"x \rightarrow^{f} y"#), [#"x \rightarrow^{f}"#, #"y"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"a \cdot_{k} b"#), [#"a \cdot_{k}"#, #"b"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"a=^{f}b"#), [#"a=^{f}"#, #"b"#])
  }

  func testKeepsUnarySignAfterBinaryOperatorWithOperand() {
    XCTAssertEqual(LatexInlineFragmenter.split(#"a \cdot -b"#), [#"a \cdot"#, #"-b"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"a + -b"#), [#"a +"#, #"-b"#])
  }

  func testDoesNotSplitInsideLeftRightDelimiters() {
    let escapedBraces = #"\left\{a+b\right\}"#
    XCTAssertEqual(LatexInlineFragmenter.split(escapedBraces), [escapedBraces])
    let bars = #"\left| a + b \right|"#
    XCTAssertEqual(LatexInlineFragmenter.split(bars), [bars])
    let named = #"\left\lbrace a + b \right\rbrace"#
    XCTAssertEqual(LatexInlineFragmenter.split(named), [named])
  }

  func testDoesNotSplitInsideMathEnvironments() {
    let matrix = #"\begin{bmatrix} a+b & c\\ d & e \end{bmatrix}"#
    XCTAssertEqual(LatexInlineFragmenter.split(matrix), [matrix])
    XCTAssertEqual(LatexInlineFragmenter.split(#"\begin{bmatrix} a+b \end{bmatrix} = C"#), [
      #"\begin{bmatrix} a+b \end{bmatrix} ="#,
      #"C"#
    ])
  }

  func testKeepsUnbracedSignedScriptsWithBase() {
    XCTAssertEqual(LatexInlineFragmenter.split(#"x^-_i + y"#), [#"x^-_i +"#, #"y"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"x^{+} + y"#), [#"x^{+} +"#, #"y"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"x_+ + y"#), [#"x_+ +"#, #"y"#])
  }

  func testReturnsOriginalLatexWhenNoBreakpointExists() {
    let latex = #"\frac{n(n+1)(2n+1)}{6}"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [latex])
  }
}
