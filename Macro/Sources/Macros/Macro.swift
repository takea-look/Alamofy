import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import Foundation


/// Implementation of the `stringify` macro, which takes an expression
/// of any type and produces a tuple containing the value of that expression
/// and the source code that produced the value. For example
///
///     #stringify(x + y)
///
///  will expand to
///
///     (x + y, "x + y")
public struct StringifyMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) -> ExprSyntax {
        guard let argument = node.arguments.first?.expression else {
            fatalError("compiler bug: the macro does not have any arguments")
        }

        return "(\(argument), \(literal: argument.description))"
    }
}

public struct AFApiMacro: PeerMacro {
    public static func expansion(
      of node: AttributeSyntax,
      providingPeersOf declaration: some DeclSyntaxProtocol,
      in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let proto = declaration.as(ProtocolDeclSyntax.self) else {
            return []
        }
        
        var baseUrl = ""
        if let argList = node.argument?.as(TupleExprElementListSyntax.self) {
            for arg in argList {
                if arg.label?.text == "baseUrl",
                   let valueExpr = arg.expression.as(StringLiteralExprSyntax.self) {
                    baseUrl = valueExpr.segments.first?.description.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                }
            }
        }
        
        var implMethods: [DeclSyntax] = []
        for member in proto.memberBlock.members {
            guard let funcDecl = member.decl.as(FunctionDeclSyntax.self) else {
                continue
            }
            
            if let getAttr = funcDecl.attributes.compactMap { $0.as(AttributeSyntax.self)
            }.first(where: { $0.attributeName.description == "GET" }) {
                var path: String = ""
                if let argList = getAttr.argument?.as(LabeledExprListSyntax.self),
                   let firstArg = argList.first,
                   let pathExpr = firstArg.expression.as(StringLiteralExprSyntax.self) {
                    
                    if let segment = pathExpr.segments.first?.as(StringSegmentSyntax.self) {
                        path = segment.content.text.trimmingCharacters(in: .whitespacesAndNewlines)
                    } else {
                        path = pathExpr.description.trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                }
                
                let funcName = funcDecl.identifier.text
                let returnType = funcDecl.signature.output?.returnType
                    .description.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines) ?? "Void"
                
                let signature = funcDecl.signature
                let input = signature.input

                let asyncKw = "async"
                let throwsKw = "throws"
                
                let finalUrl = "\(baseUrl)\(path)"

                let impl: DeclSyntax = """
                func \(raw: funcDecl.identifier.text) \(input) \(raw: asyncKw) \(raw: throwsKw) -> \(raw: returnType) {
                    return try await AF.request(\(literal: finalUrl))
                        .serializingDecodable(\(raw: returnType).self)
                        .value
                }
                """
                
                implMethods.append(impl)
            }
        }
        
        
        let protoName = proto.identifier.text
        let implName = "\(protoName)AFImpl"
        let impl: DeclSyntax = """
                public class \(raw: implName) : \(raw: protoName) {
                    \(raw: implMethods.map { $0.description }.joined(separator: "\n\n"))
                }
                """
        
        return [impl]
    }
}


public struct AlamofyCreateMacro: ExpressionMacro {
    public static func expansion(
        of node: some SwiftSyntax.FreestandingMacroExpansionSyntax,
        in context: some SwiftSyntaxMacros.MacroExpansionContext
    ) throws -> SwiftSyntax.ExprSyntax {
        guard let arg = node.argumentList.first else {
            fatalError("Macro requires a type argument")
        }
        
        let expr = arg.expression.description
        let typeName = expr.split(separator: ".").first.map(String.init) ?? ""

        let implName = "\(typeName)AFImpl()"
        return "\(raw: implName)"
        
    }
}

public struct EmptyMacro: PeerMacro {
    public static func expansion(
      of node: AttributeSyntax,
      providingPeersOf declaration: some DeclSyntaxProtocol,
      in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        return []
    }
}

@main
struct MacroPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        StringifyMacro.self,
        AFApiMacro.self,
        AlamofyCreateMacro.self,
        EmptyMacro.self
    ]
}
