import AppKit
let directory=URL(fileURLWithPath:CommandLine.arguments[1])
for size in [16,32,128,256,512] {
    for scale in [1,2] {
        let n=size*scale
        let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:n,pixelsHigh:n,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
        let g=NSGraphicsContext(bitmapImageRep:rep)!
        NSGraphicsContext.current=g
        let ctx=g.cgContext
        ctx.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
        let base=NSBezierPath(roundedRect:NSRect(x:96,y:96,width:832,height:832),xRadius:188,yRadius:188)
        ctx.saveGState()
        ctx.setShadow(offset:CGSize(width:0,height:-14),blur:28,color:NSColor.black.withAlphaComponent(0.25).cgColor)
        NSColor.white.setFill();base.fill();ctx.restoreGState()
        NSGradient(starting:NSColor.white,ending:NSColor(calibratedRed:0.91,green:0.94,blue:1,alpha:1))!.draw(in:base,angle:-90)
        let center=NSPoint(x:512,y:512)
        let arcs:[(CGFloat,CGFloat,Int)]=[(263,90,0x387bf5),(183,257,0x896bee),(136,177,0x27b498),(96,130,0xb5c8ed)]
        for (from,to,rgb) in arcs {
            let ring=NSBezierPath()
            ring.appendArc(withCenter:center,radius:246,startAngle:from,endAngle:to,clockwise:from>to)
            ring.lineWidth=118
            NSColor(calibratedRed:CGFloat(rgb>>16)/255,green:CGFloat((rgb>>8)&255)/255,blue:CGFloat(rgb&255)/255,alpha:1).setStroke()
            ring.stroke()
        }
        NSColor(calibratedRed:0.11,green:0.17,blue:0.29,alpha:1).setFill()
        NSBezierPath(ovalIn:NSRect(x:420,y:420,width:184,height:184)).fill()
        let suffix=scale==1 ? "" : "@2x"
        try rep.representation(using:.png,properties:[:])!.write(to:directory.appendingPathComponent("icon_\(size)x\(size)\(suffix).png"))
        NSGraphicsContext.current=nil
    }
}
