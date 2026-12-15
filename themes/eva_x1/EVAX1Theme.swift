// Copyright (c) 2026 SilenceXSJ
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).
// Modified 2026-12-10 for the unofficial EVA theme collection.
// Evangelion character rights remain with their respective owners.
// Generated from src/EVATheme.swift.j2 by scripts/build_themes.py.
import Foundation

// @ninebot-theme
// id: eva_x1
// swiftCase: evaX1
// kotlinCase: EVA_X1
// tier: community
// order: 1121
// name: EVA X1 · 初号机
// shortTag: 初号觉醒
// subtitle: 八角传送门开启，初号机踏裂地面
// description: 选中主题即唤醒初号机。双脚落地后踏裂底板，抬头、张颚并以气浪震动座舱。任意档位或无档位信号时均可使用，车速、功率和氮气继续驱动仪表与机体灯光。
// author: SilenceXSJ
// authorUrl: https://github.com/SilenceXSJ
// appearance: dark
// brands: all
// screens: all
// tags: scifi, mechanical, racing
// entry: drawEVAX1Theme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true
// usesGear: false

private enum AsukaStage {
    case A
    case E
    case D
    case S
    case X1
    case X2
}

private struct AsukaStagePalette {
    let kind: AsukaStage
    let code: String
    let nameplate: DashPath
    let kanjiTitle: String
    let engTag: String
    let bgKanji: [String]
    let bgNum: String
    let primary: DashColor
    let secondary: DashColor
    let danger: DashColor
    let bgGlow: DashColor
    let coreWhite: DashColor
    let powerBadge: String
    let footerStatus: String
    let compactFooterStatus: String?
    let syncBase: Double
    let portraitH: Double
    let portraitOffset: Double
    let portraitAspect: Double
}


private let evaX1 = AsukaStagePalette(
    kind: AsukaStage.X1, code: "01", nameplate: evaNameplateX1(), kanjiTitle: "初 号 覚 醒", engTag: "EVA-01",
    bgKanji: ["初", "号", "機"], bgNum: "01",
    primary: rgba(174.0, 122.0, 255.0), secondary: rgba(171.0, 255.0, 54.0), danger: rgba(255.0, 158.0, 39.0),
    bgGlow: rgba(78.0, 39.0, 144.0), coreWhite: rgba(246.0, 240.0, 255.0),
    powerBadge: "覚醒出力 // AWAKE", footerStatus: "EVA-01 // AWAKENED", compactFooterStatus: "EVA-01 // AWAKE",
    syncBase: 1.0, portraitH: 392.0, portraitOffset: -5.0,
    portraitAspect: 646.0 / 900.0
)



private let evaBlack = rgba(4.0, 5.0, 7.0)
private let evaGreen = rgba(24.0, 255.0, 138.0)
private let evaRed = rgba(255.0, 44.0, 58.0)
private let evaAmber = rgba(255.0, 154.0, 36.0)
private let asukaX1PortalTitleEnd = 0.82

private func evaLabel(_ c: DashCanvas, _ text: String, _ x: Double, _ y: Double, _ size: Double,
                            _ color: DashColor, _ align: DashTextAlign = DashTextAlign.left) {
    c.drawText(text: text, x: x, y: y, size: size, weight: DashFontWeight.bold, color: color, align: align, monoDigits: true)
}

private func evaPolygon(_ x: Double, _ y: Double, _ radius: Double, _ n: Int, _ angle: Double) -> DashPath {
    let path = DashPath()
    for i in 0..<n {
        let a = angle + toDouble(i) * 2.0 * DASH_PI / toDouble(n)
        let px = x + radius * dCos(a)
        let py = y + radius * dSin(a)
        if i == 0 {
            path.moveTo(px, py)
        } else {
            path.lineTo(px, py)
        }
    }
    path.close()
    return path
}

private func evaStripe(_ c: DashCanvas, _ box: DashRect, _ ink: DashColor, _ pitch: Double, _ scroll: Double) {
    c.save()
    c.clipRect(rect: box)
    let path = DashPath()
    var x = box.minX - box.height - pitch + dRem(scroll, pitch)
    while x < box.maxX + pitch {
        path.moveTo(x, box.maxY)
        path.lineTo(x + box.height, box.minY)
        path.lineTo(x + box.height + pitch * 0.49, box.minY)
        path.lineTo(x + pitch * 0.49, box.maxY)
        path.close()
        x += pitch
    }
    c.fillPath(path: path, color: ink)
    c.restore()
}

// DashCanvas has no shared hypot helper. Normalize first so four Newton steps cover every screen size.
private func evaDistance(_ x: Double, _ y: Double) -> Double {
    let scale = dMax(dAbs(x), dAbs(y))
    guard scale > 0.0 else { return 0.0 }
    let ratio = dMin(dAbs(x), dAbs(y)) / scale
    let square = 1.0 + ratio * ratio
    var root = 1.0
    var iteration = 0
    while iteration < 4 {
        root = (root + square / root) * 0.5
        iteration += 1
    }
    return root * scale
}

private struct EVAFrame {
    let ctx: DashThemeContext
    let stage: ResponsiveStage
    let screen: DashRect
    let preferredPortraitX: Double
    let portraitLane: DashRect
    let heroY: Double
    let footerY: Double
    let deck: DashRect
    let pocket: DashRect
    let mapMix: Double
    let ground: EVAGroundFrame?
}

// Keep a whole portrait on the roomier side of each native overlay, including mirrored layouts.
private func evaAvoidOverlay(_ lane: DashRect, _ mask: DashRect) -> DashRect {
    if mask.maxX <= lane.minX || mask.minX >= lane.maxX || mask.maxY <= lane.minY || mask.minY >= lane.maxY {
        return lane
    }
    let left = dMax(0.0, mask.minX - lane.minX)
    let right = dMax(0.0, lane.maxX - mask.maxX)
    let above = dMax(0.0, mask.minY - lane.minY)
    let below = dMax(0.0, lane.maxY - mask.maxY)
    if dMin(lane.height, dMax(left, right)) >= dMin(lane.width, dMax(above, below)) {
        let width = dMax(left, right)
        return DashRect(x: left >= right ? lane.x : lane.maxX - width, y: lane.y, width: width, height: lane.height)
    }
    let height = dMax(above, below)
    return DashRect(x: lane.x, y: above >= below ? lane.y : lane.maxY - height, width: lane.width, height: height)
}

private func evaLayout(_ ctx: DashThemeContext, _ ground: EVAGroundFrame?) -> EVAFrame {
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let m = ctx.metrics
    let left = stage.navDockedLeft
    let footerY = work.maxY - mHy(m, 62.0)
    let panelH = footerY - work.minY
    let deckW = work.width * 0.318
    let pad = mWx(m, 24.0)
    let deckX = left ? work.minX + pad : work.maxX - pad - deckW
    let deck = DashRect(x: deckX, y: work.minY, width: deckW, height: panelH)
    let pocketW = work.width * 0.229
    let pocketX = left ? work.maxX - pad - pocketW : work.minX + pad
    var pocketTop = work.minY + panelH * 0.63
    var pocketEnd = footerY - mHy(m, 8.0)
    let preferredX = work.midX + (left ? mWx(m, 60.0) : -mWx(m, 60.0))
    let portraitMinX = left ? deck.maxX : pocketX + pocketW
    let portraitMaxX = left ? pocketX : deck.minX
    var lane = DashRect(x: portraitMinX, y: work.minY, width: portraitMaxX - portraitMinX, height: work.height)
    if let fk = ctx.screen.floatingKeepout {
        lane = evaAvoidOverlay(lane, fk)
        if ctx.screen.floatingAnchor == KeepoutAnchor.topLeft || ctx.screen.floatingAnchor == KeepoutAnchor.topRight {
            pocketTop = dMax(pocketTop, fk.maxY + mHy(m, 12.0))
        } else if ctx.screen.floatingAnchor == KeepoutAnchor.bottomRight || ctx.screen.floatingAnchor == KeepoutAnchor.bottomLeft {
            pocketTop = work.minY + mHy(m, 24.0)
            pocketEnd = dMin(pocketEnd, fk.minY - mHy(m, 12.0))
        }
    }
    for mask in ctx.screen.extraKeepouts {
        lane = evaAvoidOverlay(lane, mask)
    }
    let margin = mPx(m, 6.0)
    let nav = ctx.effectiveNav
    let mapMode = !m.isCompactScreen && !nav.simpleMode && nav.status == NavigationStatus.navigating
    let pocket = DashRect(x: pocketX, y: pocketTop, width: pocketW, height: dMin(mHy(m, 126.0), pocketEnd - pocketTop))
    return EVAFrame(ctx: ctx, stage: stage, screen: DashRect(x: 0.0, y: 0.0, width: ctx.screen.width, height: ctx.screen.height),
                          preferredPortraitX: preferredX, portraitLane: lane.insetBy(dx: margin, dy: margin),
                          heroY: work.minY + panelH * 0.508, footerY: footerY, deck: deck, pocket: pocket,
                          mapMix: mapMode ? stage.navMixEase : 0.0, ground: ground)
}

private func evaGroundPressure(_ ctx: DashThemeContext, _ previous: Double) -> Double {
    let drive = ctx.signals.hasPower ? ctx.power.outputFrac : 0.0
    let load = 0.46 * ctx.fx.speedFrac + 0.54 * drive
    if load > previous {
        return ctx.fx.didSnap ? load : reactiveExpEase(previous, load, ctx.fx.dt, 0.22)
    }
    return previous
}

public func drawEVAX1Theme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    // The host advances its reactive state inside beginReactiveThemeFrame.
    // Capture the opening clock first so a vehicle gear change cannot restart it.
    let selected = reactiveFX.activeThemeKey == "eva_x1"
    let lastStamp = reactiveFX.lastStamp
    let previousPhase = reactiveFX.ambientPhase
    let previousPressure = reactiveFX.warpSurge
    let ctx = beginReactiveThemeFrame(themeKey: "eva_x1", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let current = evaX1
    let duration = 1.18
    let continuing = selected && ctx.now >= lastStamp
    let delay = duration * asukaX1PortalTitleEnd
    let timeline = delay + 2.0 * asukaX1BreathPeriod
    var elapsed = continuing ? previousPhase * timeline + (ctx.now - lastStamp) : 0.0
    if elapsed >= timeline {
        elapsed = delay + asukaX1BreathPeriod + dRem(elapsed - delay, asukaX1BreathPeriod)
    }
    let age = dMax(0.0, elapsed - delay)
    let pressure = elapsed >= delay ? evaGroundPressure(ctx, continuing ? previousPressure : 0.0) : 0.0
    reactiveFX.ambientPhase = elapsed / timeline
    reactiveFX.warpSurge = pressure
    let ground = evaGroundFrame(age, pressure, elapsed >= duration)
    let frame = evaLayout(ctx, ground)
    let changing = elapsed < duration
    if changing {
        renderAsukaGearTransition(canvas, frame, current, current, elapsed / duration)
    } else if let release = ground.roarRelease {
        asukaX1RoarScene(canvas, frame, current, release)
    } else {
        evaScene(canvas, frame, current, 1.0)
    }
    // Keep moving effects out of the 480×272 panel's native ABS/lock, TCS
    // and lamp clusters. These positions are fixed to the glass (issue #1).
    if ctx.screen.id == "4.3inch" {
        canvas.fillRect(rect: DashRect(x: 162.0, y: 246.0, width: 58.0, height: 24.0), color: evaBlack)
        canvas.fillRect(rect: DashRect(x: 270.0, y: 246.0, width: 30.0, height: 24.0), color: evaBlack)
        if changing {
            canvas.fillRect(rect: DashRect(x: 375.0, y: 249.0, width: 105.0, height: 21.0), color: evaBlack)
        }
    }
}

private func evaNavViewportSlot(_ f: EVAFrame) -> SlotPlacement {
    let dock = f.stage.navSlot.rect
    let visible = DashRect(x: dock.x, y: dock.y, width: dock.width, height: dock.height * f.mapMix)
    return SlotPlacement(rect: visible, alpha: f.mapMix, scale: f.stage.navSlot.scale)
}

private struct AsukaX1Projection {
    let origin: DashPoint
    let at: DashPoint
    let scale: Double
}

private func asukaX1Project(_ c: DashCanvas, _ projection: AsukaX1Projection?) {
    if let lens = projection {
        c.translate(dx: lens.at.x, dy: lens.at.y)
        c.scale(sx: lens.scale, sy: lens.scale)
        c.translate(dx: -lens.origin.x, dy: -lens.origin.y)
    }
}

// Clip readable layers in physical screen coordinates, before applying a moving slice's offset.
private func evaScene(_ canvas: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ hud: Double,
                      _ zoom: Double = 1.0, _ dx: Double = 0.0, _ dy: Double = 0.0, _ spin: Double = 0.0,
                      camera: AsukaX1Projection? = nil, refraction: AsukaX1Projection? = nil, lite: Bool = false) {
    let portrait = evaPortraitRect(f, g, zoom)
    let fixedMap = !lite && camera != nil && refraction == nil && f.mapMix > 0.015
    canvas.save()
    asukaX1Project(canvas, refraction)
    asukaX1Project(canvas, camera)
    canvas.translate(dx: dx, dy: dy)
    evaBackdrop(canvas, f, g, portrait, lite)
    if !lite && g.kind == AsukaStage.X1 && portrait.height > 0.0 {
        // The gantry stands behind the loaded floor. Both sit beneath the dashboard overlays.
        evaStageHardware(canvas, f, g, portrait)
        let work = f.stage.workRect
        canvas.clipRect(rect: DashRect(x: work.x, y: work.y, width: work.width, height: f.footerY - work.y))
        evaGroundCracks(canvas, f, asukaX1Pose(portrait, spin))
    }

    canvas.restore()
    canvas.save()
    canvas.clipOutKeepouts()
    if fixedMap {
        canvas.save()
    }
    asukaX1Project(canvas, refraction)
    asukaX1Project(canvas, camera)
    canvas.translate(dx: dx, dy: dy)
    if !lite && g.kind != AsukaStage.X1 {
        evaStageHardware(canvas, f, g, portrait)
    }
    evaWatermark(canvas, f, g, portrait.midX)
    evaPortrait(canvas, f, g, portrait, spin, lite)
    if fixedMap {
        canvas.restore()
    }
    let dock = f.stage.navSlot.rect
    if !lite && f.mapMix > 0.015 && refraction == nil {
        let slot = evaNavViewportSlot(f)
        let pal = DashThemePalette(isDark: true, bgPrimary: evaBlack, surfaceFill: g.bgGlow, surfaceStroke: g.primary,
                                   trackFill: g.bgGlow, textPrimary: g.coreWhite, textSecondary: g.secondary,
                                   textMuted: g.primary, accentPrimary: g.primary, accentSecondary: g.secondary,
                                   accentWarn: evaAmber, accentDanger: evaRed, accentRegen: evaGreen)
        drawNavViewportWidget(canvas: canvas, slot: slot, slideOffsetX: f.stage.navSlideOffsetX, ctx: f.ctx,
                              pal: pal, frameStyle: NavFrameStyle.seamlessVignette)
    }
    if fixedMap {
        asukaX1ClipOutMap(canvas, f)
        asukaX1Project(canvas, camera)
    }
    let deckTop = dLerp(f.deck.y, dock.maxY + mHy(f.ctx.metrics, 5.0), f.mapMix)
    let deck = DashRect(x: f.deck.x, y: deckTop, width: f.deck.width, height: f.footerY - deckTop)
    evaDriveDeck(canvas, f, g, deck, lite)
    if !lite {
        evaPocket(canvas, f, g)
        evaFooter(canvas, f, g)
    }
    canvas.restore()
    if hud < 1.0 {
        canvas.fillRect(rect: f.screen, color: rgba(4.0, 5.0, 7.0, 1.0 - hud))
    }
}

private func evaWatermark(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ centerX: Double) {
    let m = f.ctx.metrics
    let sign = f.stage.navDockedLeft ? 1.0 : -1.0
    for i in 0..<3 {
        evaLabel(c, g.bgKanji[i], centerX - sign * mWx(m, 132.0), f.heroY + mHy(m, -110.0 + 81.0 * toDouble(i)),
                       mSp(m, 84.0), withAlpha(g.primary, g.kind == AsukaStage.D ? 0.15 : 0.065), DashTextAlign.center)
    }
    evaLabel(c, g.bgNum, centerX + sign * mWx(m, 129.0), f.heroY + mHy(m, 34.0),
                   mSp(m, 112.0), withAlpha(g.secondary, g.kind == AsukaStage.D ? 0.12 : 0.065), DashTextAlign.center)
}

private func evaPortraitRect(_ f: EVAFrame, _ g: AsukaStagePalette, _ zoom: Double) -> DashRect {
    let m = f.ctx.metrics
    let lane = f.portraitLane
    let rei = g.kind == AsukaStage.A || g.kind == AsukaStage.E
    let travel = mHy(m, g.kind == AsukaStage.D ? 2.6 : (rei ? 1.2 : 0.0))
    // Reserve the full breathing motion for portraits framed to end at the footer.
    let footerLimit = g.portraitOffset == 0.0 ? f.footerY - travel : f.footerY + mHy(m, g.portraitOffset)
    let bottom = dMin(footerLimit, lane.maxY - travel)
    let aspect = g.portraitAspect
    let fitHeight = dMin(lane.width / aspect, bottom - travel - lane.minY)
    let height = dMax(0.0, dMin(mHy(m, g.portraitH) * zoom, fitHeight))
    let width = height * aspect
    var x = f.preferredPortraitX - width * 0.5
    var y = bottom + travel * dSin(f.ctx.now * (rei ? 1.05 : 2.4)) - height
    if g.kind == AsukaStage.X1 {
        // Register the painted boot in the revised drawing to the original cockpit
        // contact (122/646, 854/900), then fit the whole assembly beside native overlays.
        x += (asukaGroundContact.x - asukaGroundNear.sole.x) * width / 646.0
        y += (asukaGroundContact.y - asukaGroundNear.sole.y) * height / 900.0
        // Leave the foreshortened near knee and lance fully visible above the footer.
        y = dMin(y, dMin(f.footerY, lane.maxY) - height)
    }

    return DashRect(x: dClamp(x, lane.minX, lane.maxX - width), y: y, width: width, height: height)
}

private func evaUnit01Silhouette(_ c: DashCanvas, _ f: EVAFrame, _ rect: DashRect, _ spin: Double) {
    let body = asukaX1Pose(rect, spin)
    let phase = dRem(f.ground?.elapsed ?? 0.0, asukaX1BreathPeriod)
    let face = asukaX1FacePose(body, phase, false)
    asukaSpriteDraw(c, "eva_stage_x1", body)
    asukaSpriteDraw(c, "eva_stage_x1_head", face.head)
    asukaSpriteDraw(c, "eva_stage_x1_jaw", face.jaw)
}

private func evaPortrait(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ rect: DashRect, _ spin: Double, _ lite: Bool) {
    guard rect.height > 0.0 else { return }
    let m = f.ctx.metrics
    let nitro = f.ctx.fx.nitroMix
    c.save()
    c.clipRect(rect: DashRect(x: f.stage.workRect.x, y: f.stage.workRect.y, width: f.stage.workRect.width, height: f.deck.height))
    if lite {
        evaUnit01Silhouette(c, f, rect, spin)
        c.restore()
        return
    }
    c.drawRadialGlow(cx: rect.midX, cy: rect.maxY - rect.height * 0.56, radius: rect.height * (g.kind == AsukaStage.X1 ? 0.38 : 0.52),
                     innerColor: withAlpha(g.primary, 0.24), outerColor: withAlpha(g.primary, 0.0))
    evaUnit01(c, f, g, rect, spin, nitro)
    if g.kind == AsukaStage.X1 {
        c.restore()
        return
    }
    let waistCrop = g.kind == AsukaStage.A || g.kind == AsukaStage.E || g.kind == AsukaStage.S
    let fadeHeight = waistCrop ? dMin(mHy(m, 46.0), rect.height * 0.13) : mHy(m, 22.0)
    let fadeEnd = waistCrop ? dMin(rect.maxY, f.footerY) : f.footerY
    let fade = DashRect(x: f.stage.workRect.x, y: fadeEnd - fadeHeight, width: f.stage.workRect.width, height: fadeHeight)
    c.fillLinearGradient(rect: fade, x1: 0.0, y1: fade.minY, x2: 0.0, y2: fade.maxY,
                         colors: [withAlpha(evaBlack, 0.0), withAlpha(evaBlack, waistCrop ? 1.0 : 0.92)])
    c.restore()
}

// All parts keep the master's artboard. Ink, clips and lights use the same pivot and
// scale-then-rotate order as drawImage on both platforms.
private struct AsukaSpritePose {
    let w: Double
    let h: Double
    let pivot: DashPoint
    let at: DashPoint
    let unit: Double
    let stretch: Double
    let degrees: Double
}

private func asukaSpriteRoot(_ rect: DashRect, _ w: Double, _ h: Double, _ spin: Double) -> AsukaSpritePose {
    return AsukaSpritePose(w: w, h: h, pivot: DashPoint(x: w * 0.5, y: h * 0.5), at: DashPoint(x: rect.midX, y: rect.midY),
                           unit: rect.height / h, stretch: 1.0, degrees: spin * 180.0 / DASH_PI)
}

private func asukaSpritePoint(_ p: AsukaSpritePose, _ x: Double, _ y: Double) -> DashPoint {
    let dx = (x - p.pivot.x) * p.unit
    let dy = (y - p.pivot.y) * p.unit * p.stretch
    let a = p.degrees * DASH_PI / 180.0
    return DashPoint(x: p.at.x + dx * dCos(a) - dy * dSin(a), y: p.at.y + dx * dSin(a) + dy * dCos(a))
}

// A joint follows its parent's attachment point. Axial compression belongs to the
// torso itself, so the skull and arms stay rigid as the shoulders drop.
private func asukaSpriteJoint(_ parent: AsukaSpritePose, _ x: Double, _ y: Double, _ degrees: Double = 0.0,
                              _ scale: Double = 1.0, _ stretch: Double = 1.0, _ dx: Double = 0.0, _ dy: Double = 0.0) -> AsukaSpritePose {
    return AsukaSpritePose(w: parent.w, h: parent.h, pivot: DashPoint(x: x, y: y), at: asukaSpritePoint(parent, x + dx, y + dy),
                           unit: parent.unit * scale, stretch: stretch, degrees: parent.degrees + degrees)
}

private func asukaSpriteDraw(_ c: DashCanvas, _ name: String, _ p: AsukaSpritePose, _ alpha: Double = 1.0, _ additive: Bool = false) {
    c.drawImage(name: name, cx: p.at.x, cy: p.at.y, width: p.w * p.unit, height: p.h * p.unit, anchorX: p.pivot.x / p.w,
                anchorY: p.pivot.y / p.h, rotationDeg: p.degrees, scaleY: p.stretch, alpha: alpha, additive: additive)
}

private func asukaSpriteGlow(_ c: DashCanvas, _ p: AsukaSpritePose, _ x: Double, _ y: Double, _ radius: Double, _ ink: DashColor, _ alpha: Double) {
    let center = asukaSpritePoint(p, x, y)
    c.drawRadialGlow(cx: center.x, cy: center.y, radius: radius * p.unit, innerColor: withAlpha(ink, alpha), outerColor: withAlpha(ink, 0.0))
}


private struct AsukaGroundKnot {
    let at: DashPoint
    let width: Double
}

private func asukaGroundKnot(_ x: Double, _ y: Double, _ width: Double) -> AsukaGroundKnot {
    return AsukaGroundKnot(at: DashPoint(x: x, y: y), width: width)
}

private struct AsukaGroundRift {
    let stops: [AsukaGroundKnot]
    let delay: Double
}

// Width is the settled opening at each bend. Branches grow from a bend of their parent.
private let asukaGroundNearRifts = [
    AsukaGroundRift(stops: [asukaGroundKnot(0.0, 0.0, 17.0), asukaGroundKnot(22.0, 2.0, 19.0), asukaGroundKnot(44.0, 11.0, 8.0),
                            asukaGroundKnot(63.0, 8.0, 16.0), asukaGroundKnot(85.0, 15.0, 7.0), asukaGroundKnot(79.0, 23.0, 13.0),
                            asukaGroundKnot(108.0, 17.0, 12.0), asukaGroundKnot(136.0, 27.0, 5.0), asukaGroundKnot(158.0, 16.0, 12.0),
                            asukaGroundKnot(196.0, 20.0, 7.0), asukaGroundKnot(224.0, 4.0, 10.5), asukaGroundKnot(254.0, 8.0, 5.0),
                            asukaGroundKnot(272.0, -5.0, 9.0), asukaGroundKnot(294.0, -3.0, 4.0), asukaGroundKnot(327.0, -21.0, 7.0),
                            asukaGroundKnot(364.0, -16.0, 3.5), asukaGroundKnot(383.0, -27.0, 6.0), asukaGroundKnot(414.0, -25.0, 3.0),
                            asukaGroundKnot(445.0, -41.0, 4.5), asukaGroundKnot(484.0, -40.0, 2.0), asukaGroundKnot(527.0, -54.0, 0.0)], delay: 0.0),
    AsukaGroundRift(stops: [asukaGroundKnot(0.0, 0.0, 14.0), asukaGroundKnot(-21.0, 5.0, 9.0), asukaGroundKnot(-43.0, 2.0, 16.0),
                            asukaGroundKnot(-59.0, 13.0, 7.0), asukaGroundKnot(-78.0, 12.0, 11.0), asukaGroundKnot(-103.0, 20.0, 6.0),
                            asukaGroundKnot(-127.0, 9.0, 12.0), asukaGroundKnot(-153.0, 11.0, 7.0), asukaGroundKnot(-181.0, -2.0, 12.5),
                            asukaGroundKnot(-218.0, 4.0, 6.0), asukaGroundKnot(-253.0, -9.0, 9.0), asukaGroundKnot(-264.0, -6.0, 4.0),
                            asukaGroundKnot(-289.0, -19.0, 8.0), asukaGroundKnot(-325.0, -14.0, 5.0), asukaGroundKnot(-345.0, -27.0, 5.5),
                            asukaGroundKnot(-386.0, -23.0, 3.0), asukaGroundKnot(-410.0, -35.0, 3.5), asukaGroundKnot(-468.0, -41.0, 0.0)], delay: 0.025),
    AsukaGroundRift(stops: [asukaGroundKnot(63.0, 8.0, 6.5), asukaGroundKnot(76.0, -6.0, 8.0), asukaGroundKnot(98.0, -7.0, 3.5),
                            asukaGroundKnot(121.0, -23.0, 6.0), asukaGroundKnot(155.0, -24.0, 3.0), asukaGroundKnot(171.0, -39.0, 4.0),
                            asukaGroundKnot(203.0, -38.0, 2.0), asukaGroundKnot(238.0, -56.0, 2.5), asukaGroundKnot(282.0, -65.0, 0.0)], delay: 0.045),
    AsukaGroundRift(stops: [asukaGroundKnot(-59.0, 13.0, 5.5), asukaGroundKnot(-75.0, 26.0, 3.0),
                            asukaGroundKnot(-96.0, 27.0, 3.5), asukaGroundKnot(-127.0, 43.0, 0.0)], delay: 0.06),
    AsukaGroundRift(stops: [asukaGroundKnot(-153.0, 11.0, 6.5), asukaGroundKnot(-168.0, -5.0, 5.0), asukaGroundKnot(-192.0, -8.0, 3.0),
                            asukaGroundKnot(-207.0, -25.0, 4.0), asukaGroundKnot(-242.0, -30.0, 2.0), asukaGroundKnot(-270.0, -48.0, 0.0)], delay: 0.055),
    AsukaGroundRift(stops: [asukaGroundKnot(224.0, 4.0, 8.0), asukaGroundKnot(230.0, -13.0, 4.5), asukaGroundKnot(251.0, -18.0, 5.0),
                            asukaGroundKnot(260.0, -35.0, 2.0), asukaGroundKnot(292.0, -43.0, 3.0), asukaGroundKnot(309.0, -61.0, 0.0)], delay: 0.065),
    AsukaGroundRift(stops: [asukaGroundKnot(-253.0, -9.0, 7.0), asukaGroundKnot(-278.0, -1.0, 4.0), asukaGroundKnot(-293.0, -3.0, 5.0),
                            asukaGroundKnot(-321.0, 13.0, 2.0), asukaGroundKnot(-348.0, 14.0, 3.0), asukaGroundKnot(-377.0, 28.0, 0.0)], delay: 0.07)
]
private let asukaGroundFarRifts = [
    AsukaGroundRift(stops: [asukaGroundKnot(0.0, 0.0, 13.0), asukaGroundKnot(27.0, 5.0, 9.0), asukaGroundKnot(47.0, -5.0, 13.0),
                            asukaGroundKnot(68.0, -4.0, 6.0), asukaGroundKnot(90.0, -17.0, 9.0), asukaGroundKnot(111.0, -15.0, 4.0),
                            asukaGroundKnot(151.0, -28.0, 8.0), asukaGroundKnot(185.0, -26.0, 4.5), asukaGroundKnot(211.0, -43.0, 6.0),
                            asukaGroundKnot(257.0, -45.0, 3.5), asukaGroundKnot(281.0, -57.0, 5.0), asukaGroundKnot(337.0, -58.0, 2.0),
                            asukaGroundKnot(368.0, -72.0, 3.5), asukaGroundKnot(417.0, -73.0, 1.5), asukaGroundKnot(474.0, -88.0, 0.0)], delay: 0.0),
    AsukaGroundRift(stops: [asukaGroundKnot(0.0, 0.0, 9.0), asukaGroundKnot(-25.0, 3.0, 5.0), asukaGroundKnot(-44.0, -11.0, 9.0),
                            asukaGroundKnot(-74.0, -12.0, 5.0), asukaGroundKnot(-107.0, -26.0, 7.0), asukaGroundKnot(-145.0, -23.0, 3.5),
                            asukaGroundKnot(-177.0, -39.0, 6.0), asukaGroundKnot(-222.0, -41.0, 3.0), asukaGroundKnot(-243.0, -53.0, 4.5),
                            asukaGroundKnot(-307.0, -57.0, 2.0), asukaGroundKnot(-345.0, -70.0, 3.0), asukaGroundKnot(-414.0, -74.0, 0.0)], delay: 0.035),
    AsukaGroundRift(stops: [asukaGroundKnot(68.0, -4.0, 5.0), asukaGroundKnot(84.0, 7.0, 4.0), asukaGroundKnot(111.0, 6.0, 2.5),
                            asukaGroundKnot(143.0, 20.0, 3.0), asukaGroundKnot(181.0, 18.0, 1.5), asukaGroundKnot(214.0, 27.0, 0.0)], delay: 0.05)
]

// Coordinates of the exposed soles in the transparent 646 × 900 pose. Each boot loads a separate patch of floor.
private struct AsukaGroundSite {
    let sole: DashPoint
    let rifts: [AsukaGroundRift]
    let scale: Double
    let delay: Double
    let vertices: [DashPoint]
}

private let asukaGroundContact = DashPoint(x: 122.0, y: 854.0)
private let asukaGroundNear = AsukaGroundSite(
    sole: DashPoint(x: 228.0, y: 821.5), rifts: asukaGroundNearRifts, scale: 1.0, delay: 0.0,
    vertices: [
        DashPoint(x: 0.0, y: 0.0), DashPoint(x: -14.0, y: -5.0), DashPoint(x: -3.0, y: -12.0),
        DashPoint(x: 15.0, y: -8.0), DashPoint(x: 22.0, y: 1.0), DashPoint(x: 13.0, y: 9.0),
        DashPoint(x: -5.0, y: 12.0), DashPoint(x: -21.0, y: 5.0), DashPoint(x: -42.0, y: -10.0),
        DashPoint(x: -29.0, y: -21.0), DashPoint(x: 9.0, y: -34.0), DashPoint(x: 30.0, y: -26.0),
        DashPoint(x: 66.0, y: -13.0), DashPoint(x: 70.0, y: 6.0), DashPoint(x: 46.0, y: 23.0),
        DashPoint(x: 6.0, y: 31.0), DashPoint(x: -20.0, y: 23.0), DashPoint(x: -43.0, y: 13.0),
        DashPoint(x: -56.0, y: 1.0)
    ]
)

private let asukaGroundFar = AsukaGroundSite(
    sole: DashPoint(x: 371.5, y: 636.5), rifts: asukaGroundFarRifts, scale: 0.72, delay: 0.10,
    vertices: [
        DashPoint(x: 0.0, y: 0.0), DashPoint(x: -9.0, y: -7.0), DashPoint(x: 6.0, y: -9.0),
        DashPoint(x: 20.0, y: -4.0), DashPoint(x: 18.0, y: 5.0), DashPoint(x: 6.0, y: 13.0),
        DashPoint(x: -11.0, y: 9.0), DashPoint(x: -19.0, y: 1.0), DashPoint(x: -37.0, y: -14.0),
        DashPoint(x: -16.0, y: -24.0), DashPoint(x: 14.0, y: -20.0), DashPoint(x: 39.0, y: -15.0),
        DashPoint(x: 60.0, y: -2.0), DashPoint(x: 51.0, y: 12.0), DashPoint(x: 30.0, y: 24.0),
        DashPoint(x: -1.0, y: 29.0), DashPoint(x: -26.0, y: 18.0), DashPoint(x: -53.0, y: 8.0),
        DashPoint(x: -44.0, y: -4.0)
    ]
)

// Neighbours share corners before impact, so separating them exposes matching fracture faces.
private struct AsukaGroundPlate {
    let corners: [Int]
    let heave: Double
    let tone: Int
}

private let asukaGroundPlates = [
    AsukaGroundPlate(corners: [0, 1, 2, 3], heave: -8.0, tone: 0),
    AsukaGroundPlate(corners: [0, 3, 4, 5], heave: -5.4, tone: 1),
    AsukaGroundPlate(corners: [0, 5, 6, 7], heave: -10.0, tone: 0),
    AsukaGroundPlate(corners: [0, 7, 1], heave: -6.5, tone: 0),
    AsukaGroundPlate(corners: [1, 8, 9, 2], heave: 6.9, tone: 1),
    AsukaGroundPlate(corners: [2, 9, 10, 3], heave: 4.2, tone: 0),
    AsukaGroundPlate(corners: [3, 10, 11, 12, 4], heave: 14.0, tone: 2),
    AsukaGroundPlate(corners: [4, 12, 13, 5], heave: 5.6, tone: 1),
    AsukaGroundPlate(corners: [5, 13, 14, 15, 6], heave: 12.0, tone: 1),
    AsukaGroundPlate(corners: [6, 15, 16, 7], heave: 4.8, tone: 2),
    AsukaGroundPlate(corners: [7, 16, 17, 18, 1], heave: 7.7, tone: 1),
    AsukaGroundPlate(corners: [1, 18, 8], heave: 3.3, tone: 0)
]

struct AsukaGroundPaths {
    let hollow: DashPath
    let scarp: DashPath
    let scarpShade: DashPath
    let bed: DashPath
    let leftRiftBed: DashPath
    let shelves: DashPath
    let face: DashPath
    let side: DashPath
    let tops: [DashPath]
    let facets: DashPath
    let splits: DashPath
    let edge: DashPath
    let seam: DashPath
    let chips: DashPath
    let chipFaces: DashPath
}

private func asukaGroundPolygon(_ path: DashPath, _ points: [DashPoint]) {
    guard points.count >= 3 else { return }
    path.moveTo(points[0].x, points[0].y)
    for i in 1..<points.count {
        path.lineTo(points[i].x, points[i].y)
    }
    path.close()
}

// Clip the resting surface at the advancing pressure front so plates break out from the boot outwards.
private func asukaGroundFront(_ outline: [DashPoint], _ nx: Double, _ ny: Double, _ reach: Double) -> [DashPoint] {
    var result: [DashPoint] = []
    var last = outline[outline.count - 1]
    var from = last.x * nx + last.y * ny
    for point in outline {
        let to = point.x * nx + point.y * ny
        if (from <= reach) != (to <= reach) {
            result.append(lerpPoint(last, point, (reach - from) / (to - from)))
        }
        if to <= reach {
            result.append(point)
        }
        last = point
        from = to
    }
    return result
}

private func asukaGroundStone(_ paths: AsukaGroundPaths, _ site: AsukaGroundSite, _ plate: AsukaGroundPlate, _ age: Double, _ pressure: Double) {
    var outline: [DashPoint] = []
    var cx = 0.0
    var cy = 0.0
    var inner = 1000.0
    for i in 0..<plate.corners.count {
        let index = plate.corners[i]
        let v = site.vertices[index]
        outline.append(v)
        cx += v.x
        cy += v.y
        inner = dMin(inner, evaDistance(v.x, v.y * 1.7))
        let next = plate.corners[(i + 1) % plate.corners.count]
        let a = site.vertices[iMin(index, next)]
        let b = site.vertices[iMax(index, next)]
        let length = evaDistance(b.x - a.x, b.y - a.y)
        if length > 14.0 && (index < 8 || next < 8) {
            let mid = lerpPoint(a, b, 0.42)
            let offset = toDouble((index + next) % 5 - 2) * 1.25 / length
            outline.append(DashPoint(x: mid.x - (b.y - a.y) * offset, y: mid.y + (b.x - a.x) * offset))
        }
    }
    cx /= toDouble(plate.corners.count)
    cy /= toDouble(plate.corners.count)
    let distance = evaDistance(cx, cy * 1.7)
    let nx = cx / distance
    let ny = cy * 1.7 / distance
    let p = dClamp((age - inner / 245.0) / 0.40, 0.0, 1.0)
    guard p > 0.0 else { return }
    let surface = asukaGroundFront(outline, nx, ny * 1.7, age * 245.0)
    guard surface.count >= 3 else { return }
    let moved = p * (2.0 - p)
    let hop = 4.0 * p * (1.0 - p)
    let impulse = dAbs(plate.heave)
    let lift = plate.heave * (plate.heave < 0.0 ? 0.70 + 1.25 * pressure : 0.48 + 0.32 * pressure) * (moved + 0.22 * hop)
    let pushX = nx * (2.4 + impulse * 0.67) * moved
    let pushY = ny * (2.1 + impulse * 0.38) * moved
    let thickness = (2.8 + impulse * 0.70) * (0.70 + 0.80 * pressure) * moved
    var top: [DashPoint] = []
    var mobility: [Double] = []
    var topX = 0.0
    var topY = 0.0
    for v in surface {
        let loose = 1.0 - smoothstep((evaDistance(v.x, v.y * 1.78) - 20.0) / 54.0)
        let tilt = dClamp(0.57 - ((v.x - cx) * nx + (v.y - cy) * ny * 1.7) / 35.0, 0.10, 1.0)
        let point = DashPoint(x: v.x + pushX * loose, y: v.y + (pushY - lift * tilt) * loose)
        top.append(point)
        topX += point.x
        topY += point.y
        mobility.append(loose)
    }
    let center = DashPoint(x: topX / toDouble(top.count), y: topY / toDouble(top.count))
    asukaGroundPolygon(paths.tops[plate.tone], top)
    for i in 0..<top.count {
        let j = (i + 1) % top.count
        let a = top[i]
        let b = top[j]
        asukaGroundPolygon(paths.bed, [surface[i], surface[j], b, a])
        if b.x < a.x {
            let bottomA = DashPoint(x: a.x, y: a.y + thickness * mobility[i])
            let bottomB = DashPoint(x: b.x, y: b.y + thickness * mobility[j])
            let face = b.y < a.y ? paths.side : paths.face
            asukaGroundPolygon(face, [a, b, bottomB, bottomA])
            if a.x - b.x > 10.0 && plate.heave > 0.0 {
                // A fresh bevel follows the tilted plate all the way back onto the floor.
                let lead = lerpPoint(a, b, 0.07)
                let lip = lerpPoint(a, b, 0.73)
                let bevel = lerpPoint(lerpPoint(a, b, 0.27), center, 0.53 * moved)
                asukaGroundPolygon(paths.facets, [a, lip, bevel])
                let inset = dMin(0.42, 2.8 * moved / dMax(1.0, evaDistance(center.x - lead.x, center.y - lead.y)))
                asukaGroundPolygon(paths.edge, [lead, lip, lerpPoint(lip, center, inset * 0.32), lerpPoint(lead, center, inset)])
                if plate.heave >= 10.0 && a.x - b.x > 17.0 {
                    let root = lerpPoint(a, b, 0.35)
                    let elbow = lerpPoint(lerpPoint(a, b, 0.59), center, 0.57)
                    let tip = lerpPoint(center, top[(j + 1) % top.count], 0.40)
                    asukaGroundPolygon(paths.splits, [root, elbow, tip, DashPoint(x: elbow.x - 1.35 * moved, y: elbow.y), lerpPoint(a, b, 0.48)])
                }
            }
        }
    }
}

private func asukaGroundBranchDistance(_ site: AsukaGroundSite, _ root: DashPoint) -> Double {
    let side = root.x < 0.0 ? 1 : 0
    let trunk = site.rifts[side].stops
    var distance = 0.0
    for i in 1..<trunk.count {
        let a = trunk[i - 1].at
        if a == root {
            break
        }
        let b = trunk[i].at
        distance += evaDistance(b.x - a.x, b.y - a.y)
    }
    return distance
}

private func asukaGroundFault(_ paths: AsukaGroundPaths, _ fault: AsukaGroundRift, _ originDistance: Double, _ age: Double, _ pressure: Double) {
    let limit = dLerp(180.0, 640.0, pressure)
    let wave = dClamp((age - fault.delay) / 0.92, 0.0, 1.0)
    var reach = limit * dMin(1.0, 1.40 * wave * (2.0 - wave)) - originDistance
    let direction = fault.stops[1].at.x > fault.stops[0].at.x ? 1.0 : -1.0
    let bed = direction < 0.0 ? paths.leftRiftBed : paths.bed
    let depth = 0.65 + 0.80 * pressure
    for i in 1..<fault.stops.count {
        if reach <= 0.0 {
            break
        }
        let a = fault.stops[i - 1]
        let b = fault.stops[i]
        let length = evaDistance(b.at.x - a.at.x, b.at.y - a.at.y)
        let tip = lerpPoint(a.at, b.at, dMin(1.0, reach / length))
        let w0 = a.width * depth * smoothstep(reach / 32.0)
        let w1 = b.width * depth * smoothstep((reach - length) / 32.0)
        let lipA = DashPoint(x: a.at.x, y: a.at.y - 0.16 * w0)
        let lipB = DashPoint(x: tip.x, y: tip.y - 0.16 * w1)
        let shoulderA = DashPoint(x: a.at.x - direction * 0.50 * w0, y: a.at.y - 1.65 * w0)
        let shoulderB = DashPoint(x: tip.x - direction * 0.50 * w1, y: tip.y - 1.65 * w1)
        let bankA = DashPoint(x: a.at.x, y: a.at.y + 1.08 * w0)
        let bankB = DashPoint(x: tip.x, y: tip.y + 1.08 * w1)
        // A chipped corner cuts into one bank only. It stays in place as the front passes it.
        let biteAt = dMin(reach / length, 0.35 + 0.10 * toDouble(i % 4))
        let corner = lerpPoint(a.at, b.at, biteAt)
        let biteWidth = dLerp(a.width, b.width, biteAt) * depth * smoothstep((reach - length * biteAt) / 32.0)
        let bite = DashPoint(x: corner.x - direction * 0.22 * biteWidth, y: corner.y + (i % 3 == 1 ? 1.58 : 0.70) * biteWidth)
        let toeA = lerpPoint(lipA, bankA, 0.35)
        let toeB = lerpPoint(lipB, bankB, 0.35)
        asukaGroundPolygon(paths.shelves, [shoulderA, shoulderB, lipB, lipA])
        asukaGroundPolygon(bed, [lipA, lipB, bankB, bite, bankA])
        let lit = (b.at.y - a.at.y) * direction < 2.0
        asukaGroundPolygon(lit ? paths.face : paths.side, [lipA, lipB, toeB, toeA])
        if lit && a.width >= b.width && dAbs(tip.x - a.at.x) > 12.0 {
            let bevel = lerpPoint(shoulderA, lipA, 0.58)
            asukaGroundPolygon(paths.facets, [bevel, lerpPoint(lipA, lipB, 0.73), lipA])
            let glint = lerpPoint(lipA, lipB, 0.58)
            let thickness = dMin(2.8, 0.72 * (toeA.y - lipA.y))
            asukaGroundPolygon(paths.seam, [lipA, glint, DashPoint(x: glint.x, y: glint.y + 0.28 * thickness),
                                           DashPoint(x: lipA.x, y: lipA.y + thickness)])
        } else if direction < 0.0 && !lit {
            let bevel = lerpPoint(lipB, shoulderB, 0.36)
            asukaGroundPolygon(paths.facets, [lerpPoint(lipA, lipB, 0.42), lipB, bevel])
        }
        reach -= length
    }
}

// Small splinters shear off a shared corner, turn in flight and settle against their own ground shadow.
private func asukaGroundChip(_ paths: AsukaGroundPaths, _ source: DashPoint, _ age: Double, _ delay: Double,
                             _ dx: Double, _ dy: Double, _ height: Double, _ size: Double) {
    let p = dClamp((age - delay) / (0.40 + height * 0.009), 0.0, 1.0)
    guard p > 0.0 else { return }
    let x = source.x + dx * p
    let floor = source.y + dy * p
    let arc = 4.0 * p * (1.0 - p)
    let y = floor - height * arc
    let r = size * dClamp(p * 6.0, 0.0, 1.0)
    let angle = dx * 0.08 + p * 2.1
    let pitch = dLerp(0.78, 0.29, smoothstep((p - 0.64) / 0.36))
    let ux = dCos(angle) * r
    let uy = dSin(angle) * r * pitch
    let vx = -dSin(angle) * r * 0.69
    let vy = dCos(angle) * r * pitch * 0.69
    let a = DashPoint(x: x - ux, y: y - uy)
    let b = DashPoint(x: x + vx - 0.24 * ux, y: y + vy - 0.24 * uy)
    let tip = DashPoint(x: x + ux, y: y + uy)
    let back = DashPoint(x: x - vx + 0.16 * ux, y: y - vy + 0.16 * uy)
    let depth = r * 0.34
    let shadowX = x + arc * height * 0.20
    asukaGroundPolygon(paths.bed, [DashPoint(x: shadowX - r, y: floor + depth), DashPoint(x: shadowX + r * 0.9, y: floor + 0.6),
                                   DashPoint(x: shadowX + r * 1.4, y: floor + depth), DashPoint(x: shadowX, y: floor + depth + 1.4)])
    let corners = [a, b, tip, back]
    var top: [DashPoint] = []
    for i in 0..<corners.count {
        let heel = corners[i]
        let next = corners[(i + 1) % corners.count]
        let lip = DashPoint(x: heel.x, y: heel.y - depth)
        top.append(lip)
        if next.x > heel.x {
            asukaGroundPolygon(paths.chipFaces, [heel, lip, DashPoint(x: next.x, y: next.y - depth), next])
        }
    }
    asukaGroundPolygon(paths.chips, top)
}

// The back wall stays attached to the surrounding floor. Its lower edge sinks toward the tread.
private func asukaGroundBasin(_ paths: AsukaGroundPaths, _ site: AsukaGroundSite, _ age: Double, _ pressure: Double) {
    let p = smoothstep(age / 0.34)
    let depth = (5.0 + 24.0 * pressure) * p
    var rim: [DashPoint] = []
    var floor: [DashPoint] = []
    for i in 8..<site.vertices.count {
        let v = site.vertices[i]
        let x = v.x * 1.35 * p
        let y = v.y * 1.08 * p
        let back = smoothstep((12.0 - v.y) / 35.0)
        rim.append(DashPoint(x: x, y: y))
        floor.append(DashPoint(x: x * (1.0 - 0.12 * back), y: y + depth * back))
    }
    asukaGroundPolygon(paths.hollow, floor)
    for i in 0..<rim.count {
        let j = (i + 1) % rim.count
        asukaGroundPolygon(paths.scarp, [rim[i], rim[j], floor[j], floor[i]])
        let cutA = lerpPoint(rim[i], floor[i], 0.32 + 0.14 * toDouble(i % 3))
        let cutB = lerpPoint(rim[j], floor[j], 0.32 + 0.14 * toDouble(j % 3))
        asukaGroundPolygon(paths.scarpShade, [cutA, cutB, floor[j], floor[i]])
    }
}

private func asukaGroundDamage(_ site: AsukaGroundSite, _ age: Double, _ pressure: Double) -> AsukaGroundPaths {
    let paths = AsukaGroundPaths(hollow: DashPath(), scarp: DashPath(), scarpShade: DashPath(), bed: DashPath(), leftRiftBed: DashPath(),
                                 shelves: DashPath(), face: DashPath(), side: DashPath(), tops: [DashPath(), DashPath(), DashPath()],
                                 facets: DashPath(), splits: DashPath(), edge: DashPath(), seam: DashPath(), chips: DashPath(), chipFaces: DashPath())
    asukaGroundBasin(paths, site, age, pressure)
    for fault in site.rifts {
        asukaGroundFault(paths, fault, asukaGroundBranchDistance(site, fault.stops[0].at), age, pressure)
    }
    for plate in asukaGroundPlates {
        asukaGroundStone(paths, site, plate, age, pressure)
    }
    let hand = site.scale < 1.0 ? -1.0 : 1.0
    asukaGroundChip(paths, site.vertices[3], age, 0.03, 51.0, 9.0 * hand, 15.0, 7.0)
    asukaGroundChip(paths, site.vertices[7], age, 0.06, -43.0, 9.0, 11.0, 5.8)
    asukaGroundChip(paths, site.vertices[5], age, 0.11, 32.0 * hand, 15.0, 7.0, 3.3)
    asukaGroundChip(paths, site.vertices[12], age, 0.16, 27.0, 11.0, 9.0, 4.1)
    asukaGroundChip(paths, site.vertices[18], age, 0.14, -32.0, -4.0, 6.0, 3.2)
    return paths
}

private let asukaGroundSettledAge = 1.0

// A low, torn dust front runs ahead of the flying stone, then clears the open fissure.
private func asukaGroundDust(_ c: DashCanvas, _ age: Double, _ strength: Double) {
    let p = dClamp(age / 0.58, 0.0, 1.0)
    guard p > 0.0 && p < 1.0 else { return }
    let travel = 1.0 - (1.0 - p) * (1.0 - p)
    let alpha = dClamp(p * 9.0, 0.0, 1.0) * (1.0 - p) * strength
    for side in 0..<2 {
        let sign = side == 0 ? -1.0 : 1.0
        let x = (side == 0 ? 92.0 : 120.0) * travel
        c.save()
        c.scale(sx: sign, sy: 1.0)
        c.translate(dx: x, dy: 9.0 * travel)
        c.scale(sx: 0.35 + travel, sy: 0.16 + travel * 0.36)
        let cloud = DashPath()
        cloud.moveTo(-53.0, 3.0)
        cloud.quadTo(-37.0, 0.0, -28.0, -5.0)
        cloud.quadTo(-30.0, -10.0, -19.0, -9.0)
        cloud.quadTo(-13.0, -18.0, -6.0, -13.0)
        cloud.quadTo(-2.0, -11.0, -4.0, -8.0)
        cloud.quadTo(5.0, -10.0, 9.0, -4.0)
        cloud.lineTo(21.0, -2.0)
        cloud.quadTo(3.0, 3.0, -12.0, 0.0)
        cloud.close()
        c.fillPath(path: cloud, color: rgba(168.0, 152.0, 178.0, 0.47 * alpha))
        c.restore()
    }
}

private func asukaGroundAtBoot(_ c: DashCanvas, _ f: EVAFrame, _ pose: AsukaSpritePose,
                               _ site: AsukaGroundSite, _ fissures: AsukaGroundPaths?, _ elapsed: Double) {
    let t = elapsed - site.delay
    let contact = asukaSpritePoint(pose, site.sole.x, site.sole.y)
    let x = contact.x
    let y = contact.y
    let unit = pose.h * pose.unit / 400.0 * site.scale
    let sx = dMax(unit, f.stage.workRect.width * site.scale / 890.0)
    let sy = dMin(unit, (f.footerY - y) / 43.0)
    guard sx > 0.0 && sy > 0.0 else { return }
    c.save()
    c.translate(dx: x, dy: y)
    c.scale(sx: sx, sy: sy)
    let shadow = rgba(14.0, 10.0, 24.0)
    let spread = dClamp(t / 0.32, 0.0, 1.0)
    c.save()
    c.scale(sx: 1.0, sy: 0.38)
    c.drawRadialGradient(cx: 0.0, cy: 0.0, radius: 6.0 + 48.0 * spread,
                         colors: [withAlpha(shadow, 0.84), withAlpha(shadow, 0.62), withAlpha(shadow, 0.0)], locations: [0.0, 0.57, 1.0])
    c.restore()
    let age = t - 0.10
    if let paths = fissures {
        let strength = 0.32 + 0.66 * site.scale
        asukaGroundDust(c, age, strength)
        c.fillPath(path: paths.hollow, color: rgba(30.0, 23.0, 38.0, 0.90 * strength))
        c.fillPath(path: paths.scarp, color: rgba(102.0, 86.0, 117.0, strength))
        c.fillPath(path: paths.scarpShade, color: rgba(45.0, 35.0, 55.0, strength))
        c.fillPath(path: paths.shelves, color: rgba(99.0, 83.0, 111.0, 0.21 * strength))
        c.fillPath(path: paths.leftRiftBed, color: withAlpha(shadow, 0.62 * strength))
        c.fillPath(path: paths.bed, color: withAlpha(shadow, strength))
        c.fillPath(path: paths.face, color: rgba(86.0, 69.0, 101.0, strength))
        c.fillPath(path: paths.side, color: rgba(43.0, 33.0, 54.0, strength))
        let flash = 1.0 - smoothstep(age / 0.58)
        c.fillPath(path: paths.seam, color: rgba(189.0 + 24.0 * flash, 157.0 + 45.0 * flash, 211.0, strength))
        c.fillPath(path: paths.tops[0], color: rgba(54.0, 43.0, 65.0, strength))
        c.fillPath(path: paths.tops[1], color: rgba(105.0, 88.0, 120.0, strength))
        c.fillPath(path: paths.tops[2], color: rgba(145.0, 127.0, 161.0, strength))
        c.fillPath(path: paths.facets, color: rgba(156.0, 138.0, 171.0, 0.68 * strength))
        c.fillPath(path: paths.splits, color: rgba(34.0, 26.0, 42.0, strength))
        c.fillPath(path: paths.edge, color: rgba(213.0, 190.0, 224.0, strength))
        c.fillPath(path: paths.chipFaces, color: rgba(72.0, 51.0, 85.0, strength))
        c.fillPath(path: paths.chips, color: rgba(189.0, 168.0, 202.0, 0.73 * strength))
    }
    // The tread occludes the newly exposed stone even on the first visible frame.
    c.scale(sx: 1.0, sy: 0.22)
    c.drawRadialGradient(cx: -2.0, cy: -1.0, radius: 25.0 + 8.0 * spread,
                         colors: [rgba(11.0, 8.0, 16.0, 0.96), rgba(17.0, 12.0, 22.0, 0.80), rgba(17.0, 12.0, 22.0, 0.0)],
                         locations: [0.0, 0.38, 1.0])
    c.restore()
}

// The receding fault is shared by both soles. Its right bank breaks into tilted ledges.
private let asukaGroundFaultLine = [
    AsukaGroundKnot(at: asukaGroundNear.sole, width: 20.0), asukaGroundKnot(247.0, 800.0, 24.0),
    asukaGroundKnot(249.0, 784.0, 9.0), asukaGroundKnot(281.0, 767.0, 21.0),
    asukaGroundKnot(279.0, 755.0, 11.0), asukaGroundKnot(293.0, 732.0, 25.0),
    asukaGroundKnot(325.0, 718.0, 10.0), asukaGroundKnot(333.0, 696.0, 16.0),
    asukaGroundKnot(328.0, 690.0, 7.0), asukaGroundKnot(354.0, 677.0, 14.0),
    asukaGroundKnot(358.0, 660.0, 7.0), AsukaGroundKnot(at: asukaGroundFar.sole, width: 10.0)
]

struct AsukaGroundBridge {
    let shelf: DashPath
    let cut: DashPath
    let wall: DashPath
    let rim: DashPath
}

private func asukaGroundBridge(_ pose: AsukaSpritePose, _ elapsed: Double, _ pressure: Double) -> AsukaGroundBridge {
    let paths = AsukaGroundBridge(shelf: DashPath(), cut: DashPath(), wall: DashPath(), rim: DashPath())
    let last = asukaGroundFaultLine.count - 1
    let middle = last / 2
    for end in 0..<2 {
        let delay = end == 0 ? asukaGroundNear.delay : asukaGroundFar.delay
        var reach = (elapsed - 0.10 - delay) * 357.0
        let count = end == 0 ? middle : last - middle
        for i in 0..<count {
            if reach <= 0.0 {
                break
            }
            let index = end == 0 ? i : last - i
            let next = end == 0 ? index + 1 : index - 1
            let a = asukaGroundFaultLine[index]
            let b = asukaGroundFaultLine[next]
            let length = evaDistance(b.at.x - a.at.x, b.at.y - a.at.y)
            let tip = lerpPoint(a.at, b.at, dMin(1.0, reach / length))
            let w0 = a.width * (0.65 + 0.85 * pressure) * smoothstep(reach / 27.0)
            let w1 = b.width * (0.65 + 0.85 * pressure) * smoothstep((reach - length) / 27.0)
            let from = asukaSpritePoint(pose, a.at.x, a.at.y)
            let to = asukaSpritePoint(pose, tip.x, tip.y)
            let bankA = asukaSpritePoint(pose, a.at.x + w0, a.at.y + 0.20 * w0)
            let bankB = asukaSpritePoint(pose, tip.x + w1, tip.y + 0.20 * w1)
            let backA = asukaSpritePoint(pose, a.at.x + 2.50 * w0, a.at.y - 0.74 * w0)
            let backB = asukaSpritePoint(pose, tip.x + 2.50 * w1, tip.y - 0.74 * w1)
            asukaGroundPolygon(paths.shelf, [bankA, backA, backB, bankB])
            asukaGroundPolygon(paths.cut, [from, to, bankB, bankA])
            let wallA = lerpPoint(bankA, from, 0.40)
            let wallB = lerpPoint(bankB, to, 0.40)
            asukaGroundPolygon(paths.wall, [wallA, wallB, bankB, bankA])
            if dAbs(b.at.y - a.at.y) > dAbs(b.at.x - a.at.x) {
                asukaGroundPolygon(paths.rim, [bankA, lerpPoint(bankA, bankB, 0.73), lerpPoint(bankA, backA, 0.13)])
            }
            reach -= length
        }
    }
    return paths
}

private let asukaGroundArtboard = asukaSpriteRoot(DashRect(x: 0.0, y: 0.0, width: 646.0, height: 900.0), 646.0, 900.0, 0.0)

private struct EVAGroundFrame {
    let elapsed: Double
    let pressure: Double
    let near: AsukaGroundPaths?
    let far: AsukaGroundPaths?
    let bridge: AsukaGroundBridge
    let roarRelease: Double?
}

private func evaGroundFrame(_ elapsed: Double, _ pressure: Double, _ steady: Bool) -> EVAGroundFrame {
    // All twelve shards and the roar's refraction bands sample the same instant of impact.
    let quantized = toDouble(roundInt(pressure * 512.0)) / 512.0
    let settled = elapsed >= asukaGroundSettledAge + 0.10 + asukaGroundFar.delay
    let nearAge = elapsed - asukaGroundNear.delay - 0.10
    let farAge = elapsed - asukaGroundFar.delay - 0.10
    let near: AsukaGroundPaths? = nearAge > 0.0 ? asukaGroundDamage(asukaGroundNear, settled ? asukaGroundSettledAge : nearAge, quantized) : nil
    let far: AsukaGroundPaths? = farAge > 0.0 ? asukaGroundDamage(asukaGroundFar, settled ? asukaGroundSettledAge : farAge, quantized) : nil
    let bridge = asukaGroundBridge(asukaGroundArtboard, settled ? asukaGroundSettledAge : elapsed, quantized)
    let release = dRem(elapsed, asukaX1BreathPeriod) - asukaX1ReleaseAt
    let roarRelease: Double? = steady && release >= 0.0 && release < 1.45 ? release : nil
    return EVAGroundFrame(elapsed: elapsed, pressure: pressure, near: near, far: far, bridge: bridge, roarRelease: roarRelease)
}

private func asukaGroundFloor(_ c: DashCanvas, _ f: EVAFrame, _ pose: AsukaSpritePose) {
    let near = asukaSpritePoint(pose, asukaGroundNear.sole.x, asukaGroundNear.sole.y)
    let far = asukaSpritePoint(pose, asukaGroundFar.sole.x, asukaGroundFar.sole.y)
    let depth = dMax(60.0 * pose.unit, near.y - far.y)
    let horizon = far.y - depth * 0.95
    let floor = DashRect(x: f.stage.workRect.x, y: horizon, width: f.stage.workRect.width, height: f.footerY - horizon)
    guard floor.height > 0.0 else { return }
    c.fillLinearGradient(rect: floor, x1: 0.0, y1: horizon, x2: 0.0, y2: f.footerY,
                         colors: [rgba(44.0, 37.0, 54.0, 0.0), rgba(53.0, 45.0, 62.0, 0.18), rgba(56.0, 47.0, 63.0, 0.27), rgba(43.0, 36.0, 50.0, 0.34)],
                         locations: [0.0, 0.35, 0.69, 1.0])
    // Keep the mineral tone around the weight-bearing floor and let the backdrop show through on the left.
    c.save()
    c.clipRect(rect: floor)
    c.translate(dx: dLerp(far.x, floor.maxX, 0.32), dy: floor.maxY)
    c.scale(sx: floor.width * 0.67, sy: floor.height)
    c.drawRadialGradient(cx: 0.0, cy: 0.0, radius: 1.0,
                         colors: [rgba(56.0, 47.0, 63.0, 0.56), rgba(53.0, 44.0, 62.0, 0.36), rgba(51.0, 43.0, 59.0, 0.0)],
                         locations: [0.0, 0.55, 1.0])
    c.restore()
    // One cast shadow lies across the receding floor, touching both treads.
    let shade = DashPath()
    asukaGroundPolygon(shade, [DashPoint(x: near.x - depth * 0.22, y: near.y), DashPoint(x: far.x - depth * 0.21, y: far.y - depth * 0.06),
                               DashPoint(x: far.x + depth * 0.40, y: far.y - depth * 0.02), DashPoint(x: far.x + depth * 1.14, y: far.y + depth * 0.27),
                               DashPoint(x: far.x + depth * 0.79, y: far.y + depth * 0.48), DashPoint(x: near.x + depth * 1.16, y: near.y + depth * 0.14),
                               DashPoint(x: near.x + depth * 0.43, y: near.y + depth * 0.21)])
    c.save()
    c.clipPath(path: shade)
    c.fillLinearGradient(rect: floor, x1: near.x, y1: near.y, x2: far.x + depth, y2: near.y + depth * 0.25,
                         colors: [rgba(20.0, 15.0, 27.0, 0.66), rgba(23.0, 17.0, 31.0, 0.33), rgba(23.0, 17.0, 31.0, 0.0)])
    c.restore()
}

private func asukaGroundJoin(_ c: DashCanvas, _ pose: AsukaSpritePose, _ ground: EVAGroundFrame) {
    c.save()
    let paths: AsukaGroundBridge
    if pose.degrees == 0.0 {
        let origin = asukaSpritePoint(pose, 0.0, 0.0)
        c.translate(dx: origin.x, dy: origin.y)
        c.scale(sx: pose.unit, sy: pose.unit * pose.stretch)
        paths = ground.bridge
    } else {
        // The outgoing X2 shards rotate the two contacts with their piece of the floor.
        paths = asukaGroundBridge(pose, ground.elapsed, toDouble(roundInt(ground.pressure * 512.0)) / 512.0)
    }
    c.fillPath(path: paths.shelf, color: rgba(100.0, 82.0, 113.0, 0.28))
    c.fillPath(path: paths.cut, color: rgba(21.0, 14.0, 30.0))
    c.fillPath(path: paths.wall, color: rgba(94.0, 73.0, 111.0))
    c.fillPath(path: paths.rim, color: rgba(170.0, 146.0, 184.0, 0.86))
    c.restore()
}

private func evaGroundCracks(_ c: DashCanvas, _ f: EVAFrame, _ pose: AsukaSpritePose) {
    guard let ground = f.ground else { return }
    let elapsed = ground.elapsed
    asukaGroundFloor(c, f, pose)
    asukaGroundJoin(c, pose, ground)
    asukaGroundAtBoot(c, f, pose, asukaGroundFar, ground.far, elapsed)
    asukaGroundAtBoot(c, f, pose, asukaGroundNear, ground.near, elapsed)
}

private func asukaGroundTreadLip(_ c: DashCanvas, _ pose: AsukaSpritePose, _ site: AsukaGroundSite, _ elapsed: Double, _ pressure: Double) {
    let pressed = smoothstep((elapsed - 0.10 - site.delay) / 0.34)
    guard pressed > 0.0 else { return }
    let contact = asukaSpritePoint(pose, site.sole.x, site.sole.y)
    let depth = (2.5 + 6.0 * pressure) * pressed
    c.save()
    c.translate(dx: contact.x, dy: contact.y)
    c.scale(sx: pose.unit * site.scale, sy: pose.unit * site.scale)
    let lip = evaContour([-19.0, 2.0, -8.0, -0.32 * depth, -3.0, -depth, 5.0, -0.62 * depth,
                               9.0, -0.74 * depth, 21.0, 1.5, 10.0, 3.6, -7.0, 3.0])
    c.fillPath(path: lip, color: rgba(48.0, 37.0, 57.0, pressed))
    c.restore()
}

// Centers are fractions of the SVG viewBox. Halo radii are fractions of its height.

private struct EVALens {
    let x: Double
    let y: Double
    let radius: Double
}

private let evaUnit01Lenses = [
    EVALens(x: 221.6 / 646.0, y: 307.5 / 900.0, radius: 11.0 / 900.0),
    EVALens(x: 264.6 / 646.0, y: 302.8 / 900.0, radius: 9.0 / 900.0)
]


private func asukaX1Quad(_ path: DashPath, _ a: DashPoint, _ b: DashPoint, _ c: DashPoint, _ d: DashPoint) {
    path.moveTo(a.x, a.y)
    path.lineTo(b.x, b.y)
    path.lineTo(c.x, c.y)
    path.lineTo(d.x, d.y)
    path.close()
}

private let asukaX1MouthRim = [
    DashPoint(x: 214.0, y: 326.6), DashPoint(x: 231.5, y: 330.9), DashPoint(x: 246.0, y: 335.0),
    DashPoint(x: 250.0, y: 336.2), DashPoint(x: 259.0, y: 329.5), DashPoint(x: 268.0, y: 322.0)
]

// The sockets, grinding faces and short cutting edges turn with their respective castings.
private func asukaX1Tooth(_ enamel: DashPath, _ shade: DashPath, _ pose: AsukaSpritePose,
                          _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ tx: Double, _ ty: Double, _ cut: Double) {
    let left = asukaSpritePoint(pose, x1, y1)
    let right = asukaSpritePoint(pose, x2, y2)
    let depth = ty - 0.5 * (y1 + y2)
    let shoulder = asukaSpritePoint(pose, x2 - 0.35, y2 + 0.42 * depth)
    let bevel = asukaSpritePoint(pose, tx + 0.5 * cut, ty - 0.16 * depth)
    let edge = asukaSpritePoint(pose, tx - 0.5 * cut, ty)
    enamel.moveTo(left.x, left.y)
    enamel.lineTo(right.x, right.y)
    enamel.lineTo(shoulder.x, shoulder.y)
    enamel.lineTo(bevel.x, bevel.y)
    enamel.lineTo(edge.x, edge.y)
    enamel.close()
    asukaX1Quad(shade, lerpPoint(left, right, 0.55), right, shoulder, bevel)
}

// Both rims trace the bite seam in the SVG. The cheek intakes sit outside this opening.
private func asukaX1Throat(_ c: DashCanvas, _ face: AsukaX1FacePose, _ release: Double?) {
    // Steel guide rails bridge the ends of the bite under the fixed cheek intakes.
    let guides = DashPath()
    let guideBevels = DashPath()
    let walls = DashPath()
    for i in 0..<2 {
        let index = i == 0 ? 0 : asukaX1MouthRim.count - 1
        let p = asukaX1MouthRim[index]
        let hinge = i == 0 ? DashPoint(x: 208.1, y: 325.0) : DashPoint(x: 274.0, y: 317.6)
        let atSkull = asukaSpritePoint(face.head, hinge.x, hinge.y)
        let atJaw = asukaSpritePoint(face.jaw, hinge.x, hinge.y)
        let top = asukaSpritePoint(face.head, p.x, p.y)
        let bottom = asukaSpritePoint(face.jaw, p.x, p.y)
        asukaX1Quad(guides, atSkull, top, bottom, atJaw)
        asukaX1Quad(guideBevels, lerpPoint(atSkull, top, 0.21), lerpPoint(atSkull, top, 0.58),
                    lerpPoint(atJaw, bottom, 0.59), lerpPoint(atJaw, bottom, 0.30))
        let inset = i == 0 ? 6.0 : -4.5
        let upperWall = asukaSpritePoint(face.head, p.x + inset, p.y)
        let lowerWall = asukaSpritePoint(face.jaw, p.x + 0.45 * inset, p.y)
        asukaX1Quad(walls, top, bottom, lowerWall, lerpPoint(upperWall, lowerWall, 0.34))
    }
    c.fillPath(path: guides, color: rgba(30.0, 31.0, 40.0))
    c.fillPath(path: guideBevels, color: rgba(82.0, 86.0, 102.0))
    let throat = DashPath()
    for i in 0..<asukaX1MouthRim.count {
        let p = asukaX1MouthRim[i]
        let top = asukaSpritePoint(face.head, p.x, p.y)
        if i == 0 {
            throat.moveTo(top.x, top.y)
        } else {
            throat.lineTo(top.x, top.y)
        }
    }
    for i in 0..<asukaX1MouthRim.count {
        let p = asukaX1MouthRim[asukaX1MouthRim.count - 1 - i]
        let lip = asukaSpritePoint(face.jaw, p.x, p.y)
        throat.lineTo(lip.x, lip.y)
    }
    throat.close()
    c.fillPath(path: throat, color: rgba(10.0, 8.0, 18.0))
    c.save()
    c.clipPath(path: throat)
    c.fillPath(path: walls, color: rgba(36.0, 18.0, 34.0))
    if let air = release {
        if air >= 0.0 && air < 0.20 {
            let center = asukaX1MouthCenter(face)
            let glow = dSin(DASH_PI * air / 0.20)
            c.drawRadialGlow(cx: center.x, cy: center.y, radius: 10.0 * face.head.unit,
                             innerColor: rgba(80.0, 54.0, 106.0, 0.38 * glow), outerColor: rgba(36.0, 18.0, 34.0, 0.0))
        }
    }
    let upper = DashPath()
    let upperShade = DashPath()
    asukaX1Tooth(upper, upperShade, face.head, 215.0, 326.2, 223.0, 328.2, 220.8, 334.1, 3.5)
    asukaX1Tooth(upper, upperShade, face.head, 225.2, 328.8, 234.0, 331.0, 231.1, 339.0, 4.3)
    asukaX1Tooth(upper, upperShade, face.head, 236.7, 331.5, 243.8, 333.8, 241.0, 340.1, 3.7)
    asukaX1Tooth(upper, upperShade, face.head, 246.0, 334.5, 252.3, 333.8, 249.3, 341.2, 3.3)
    asukaX1Tooth(upper, upperShade, face.head, 254.0, 332.1, 260.0, 327.9, 256.4, 337.8, 3.4)
    asukaX1Tooth(upper, upperShade, face.head, 262.0, 326.4, 267.5, 321.5, 264.5, 332.0, 3.0)
    c.fillPath(path: upper, color: rgba(222.0, 224.0, 238.0))
    c.fillPath(path: upperShade, color: rgba(132.0, 141.0, 159.0))
    let lower = DashPath()
    let lowerShade = DashPath()
    asukaX1Tooth(lower, lowerShade, face.jaw, 216.0, 327.6, 224.4, 329.8, 221.3, 323.1, 3.6)
    asukaX1Tooth(lower, lowerShade, face.jaw, 227.5, 330.7, 236.2, 333.1, 231.6, 325.0, 4.1)
    asukaX1Tooth(lower, lowerShade, face.jaw, 239.1, 334.0, 247.5, 336.1, 243.3, 329.0, 3.8)
    asukaX1Tooth(lower, lowerShade, face.jaw, 250.4, 337.0, 258.0, 331.2, 254.1, 326.7, 3.2)
    asukaX1Tooth(lower, lowerShade, face.jaw, 260.8, 329.5, 267.1, 323.8, 264.4, 320.5, 2.8)
    c.fillPath(path: lower, color: rgba(176.0, 184.0, 212.0))
    c.fillPath(path: lowerShade, color: rgba(99.0, 110.0, 139.0))
    c.restore()
}

private let asukaX1BreathPeriod = 5.0
private let asukaX1ReleaseAt = 2.36

private struct AsukaX1FacePose {
    let head: AsukaSpritePose
    let jaw: AsukaSpritePose
    let opening: Double
}

private func asukaX1FacePose(_ body: AsukaSpritePose, _ phase: Double, _ sounding: Bool = true) -> AsukaX1FacePose {
    let release = phase - asukaX1ReleaseAt
    let raised = smoothstep((phase - 0.18) / 1.48) * (1.0 - smoothstep((release - 0.29) / 1.07))
    let recoil = smoothstep(release / 0.08) * (1.0 - smoothstep((release - 0.10) / 0.30))
    var voice = 0.0
    if sounding && release >= 0.0 && release < 0.38 {
        let decay = 1.0 - smoothstep(release / 0.38)
        voice = dSin(release * 2.0 * DASH_PI * 17.0) * decay
    }
    let lift = raised - 0.17 * recoil
    // The skull pitches from the nape, keeping the brow, bite and chin on the crouching body's axis.
    let head = asukaSpriteJoint(body, 232.5, 248.0, 0.65 * lift - 0.30 * recoil + 0.12 * voice, 1.0,
                                1.0 - 0.044 * lift, -0.35 * lift, -3.7 * lift + 0.65 * recoil)
    let opening = smoothstep((phase - 0.52) / 1.55) * (1.0 - smoothstep((release - 0.30) / 0.76))
    let jaw = asukaSpriteJoint(head, 269.5, 324.2, -1.25 * opening - 0.24 * voice, 1.0 - 0.035 * opening,
                               head.stretch * (1.0 - 0.07 * opening), 1.1 * opening, 20.0 * opening + 0.55 * recoil + 1.25 * voice)
    return AsukaX1FacePose(head: head, jaw: jaw, opening: opening)
}

private func asukaX1MouthCenter(_ face: AsukaX1FacePose) -> DashPoint {
    let center = asukaX1MouthRim[2]
    let top = asukaSpritePoint(face.head, center.x, center.y)
    let bottom = asukaSpritePoint(face.jaw, center.x, center.y)
    return lerpPoint(top, bottom, 0.5)
}

private func asukaX1MouthBurst(_ c: DashCanvas, _ face: AsukaX1FacePose, _ release: Double, _ energy: Double, _ g: AsukaStagePalette) {
    guard release < 0.30 else { return }
    let origin = asukaX1MouthCenter(face)
    c.save()
    c.translate(dx: origin.x, dy: origin.y)
    c.scale(sx: face.head.unit, sy: face.head.unit)
    if release < 0.20 {
        let flash = smoothstep(release / 0.018) * (1.0 - smoothstep((release - 0.025) / 0.175)) * energy
        c.drawRadialGradient(cx: 0.0, cy: 0.0, radius: 12.0 + 32.0 * evaQuart(release / 0.20),
                             colors: [rgba(252.0, 249.0, 255.0, 0.56 * flash), withAlpha(g.primary, 0.18 * flash), withAlpha(g.primary, 0.0)],
                             locations: [0.0, 0.36, 1.0])
    }
    for i in 0..<3 {
        let p = (release - 0.045 * toDouble(i)) / 0.21
        if p > 0.0 && p < 1.0 {
            let front = evaQuart(p)
            let air = smoothstep(p / 0.10) * (1.0 - smoothstep(p)) * energy
            c.save()
            c.translate(dx: -9.0 * front, dy: 4.5 * front)
            c.scale(sx: 1.04, sy: 0.42 + 0.37 * front)
            c.drawArc(cx: 0.0, cy: 0.0, radius: 8.0 + 59.0 * front, startDeg: 0.0, endDeg: 360.0,
                      color: rgba(238.0, 232.0, 255.0, 0.67 * air), lineWidth: 3.5 - 1.3 * p, cap: DashLineCap.round)
            c.restore()
        }
    }
    if release < 0.24 {
        let p = release / 0.24
        let front = evaQuart(p)
        let streaks = DashPath()
        for i in 0..<9 {
            let n = toDouble(i)
            let a = n * 2.0 * DASH_PI / 9.0 + 0.14 * dSin(n * 4.3)
            let x = dCos(a)
            let y = dSin(a) * 0.79
            let start = 10.0 + (36.0 + 5.0 * toDouble(i % 3)) * front
            let length = (18.0 + 6.0 * toDouble((i * 2) % 5)) * front
            evaStreak(streaks, start * x, start * y, length * x, length * y, 1.8 - 0.6 * p)
        }
        let air = smoothstep(p / 0.09) * (1.0 - smoothstep(p)) * energy
        c.fillPath(path: streaks, color: rgba(245.0, 241.0, 255.0, 0.60 * air))
    }
    c.restore()
}

private func asukaX1Face(_ c: DashCanvas, _ body: AsukaSpritePose, _ phase: Double, _ energy: Double,
                         _ g: AsukaStagePalette, _ roarRelease: Double?, _ nitro: Double) {
    let face = asukaX1FacePose(body, phase, roarRelease != nil)
    let pose = face.head
    let release = phase - asukaX1ReleaseAt
    if face.opening > 0.0 {
        asukaX1Throat(c, face, roarRelease)
    }
    asukaSpriteDraw(c, "eva_stage_x1_head", pose)
    asukaSpriteDraw(c, "eva_stage_x1_jaw", face.jaw)
    if let air = roarRelease {
        asukaX1MouthBurst(c, face, air, energy, g)
    }

    let focus = smoothstep((phase - 0.50) / 1.51) * (1.0 - smoothstep((release - 0.04) / 0.77))
    let flash = smoothstep(release / 0.06) * (1.0 - smoothstep((release - 0.09) / 0.31))
    let ignition = dLerp(0.64 * focus + 0.36 * flash, 1.0, nitro)
    let light = dLerp(0.34 + ignition * (0.43 + 0.23 * energy), 1.0, nitro)
    for i in 0..<evaUnit01Lenses.count {
        let lens = evaUnit01Lenses[i]
        let x = lens.x * pose.w
        let y = lens.y * pose.h
        let center = asukaSpritePoint(pose, x, y)
        asukaSpriteGlow(c, pose, x, y, lens.radius * pose.h * (1.0 + 0.55 * ignition + 0.65 * nitro), rgba(255.0, 200.0, 83.0), dLerp(0.82 * light, 1.0, nitro))
        let iris = DashPath()
        if i == 0 {
            asukaX1Quad(iris, asukaSpritePoint(pose, 213.2, 300.4), asukaSpritePoint(pose, 223.6, 306.6),
                        asukaSpritePoint(pose, 229.2, 312.5), asukaSpritePoint(pose, 219.4, 309.5))
        } else {
            asukaX1Quad(iris, asukaSpritePoint(pose, 261.0, 309.4), asukaSpritePoint(pose, 262.8, 302.5),
                        asukaSpritePoint(pose, 267.7, 296.0), asukaSpritePoint(pose, 266.0, 304.5))
        }
        c.fillPath(path: iris, color: rgba(255.0, 242.0, 184.0, light))
        let length = (i == 0 ? -1.0 : 0.71) * (4.0 + 25.0 * ignition)
        let tip = asukaSpritePoint(pose, x + length, y - length * 0.13)
        let flare = DashPath()
        evaStreak(flare, center.x, center.y, tip.x - center.x, tip.y - center.y, (0.55 + 0.95 * ignition) * pose.unit)
        c.fillPath(path: flare, color: rgba(255.0, 217.0, 126.0, light))
    }
}

private func asukaX1Pose(_ rect: DashRect, _ spin: Double) -> AsukaSpritePose {
    let base = asukaSpriteRoot(rect, 646.0, 900.0, 0.0)
    return asukaSpriteJoint(base, asukaGroundNear.sole.x, asukaGroundNear.sole.y, spin * 180.0 / DASH_PI)
}

private struct AsukaX1Pulse {
    let delay: Double
    let duration: Double
    let quartWeight: Double
    let quartSpan: Double
    let reach: Double
    let initialWidth: Double
    let finalWidth: Double
    let strength: Double
}

private let asukaX1Pulses = [
    AsukaX1Pulse(delay: 0.00, duration: 0.96, quartWeight: 0.72, quartSpan: 0.92, reach: 1.22, initialWidth: 34.0, finalWidth: 108.0, strength: 1.0),
    AsukaX1Pulse(delay: 0.12, duration: 0.98, quartWeight: 0.64, quartSpan: 1.00, reach: 1.20, initialWidth: 26.0, finalWidth: 84.0, strength: 0.78),
    AsukaX1Pulse(delay: 0.26, duration: 1.02, quartWeight: 0.55, quartSpan: 1.00, reach: 1.18, initialWidth: 20.0, finalWidth: 64.0, strength: 0.57),
    AsukaX1Pulse(delay: 0.42, duration: 1.03, quartWeight: 0.46, quartSpan: 1.00, reach: 1.16, initialWidth: 15.0, finalWidth: 46.0, strength: 0.40)
]

private let asukaX1WaveSamples = 48

private struct AsukaX1Wave {
    let index: Int
    let origin: DashPoint
    let progress: Double
    let maxRadius: Double
    let radius: Double
    let width: Double
    let crestRadius: Double
    let seamRadius: Double
    let pressure: Double
    let amplitude: Double
    let contour: [DashPoint]
}

private func asukaX1Camera(_ f: EVAFrame, _ mouth: DashPoint, _ release: Double, _ energy: Double) -> AsukaX1Projection? {
    guard release < 0.42 else { return nil }
    let center = DashPoint(x: f.screen.midX, y: f.screen.midY)
    let dx = center.x - mouth.x
    let dy = center.y - mouth.y
    let distance = dMax(1.0, evaDistance(dx, dy))
    let kick = smoothstep(release / 0.028) * (1.0 - smoothstep((release - 0.045) / 0.17))
    let decay = 1.0 - smoothstep(release / 0.42)
    let x = 0.88 * decay * dSin(release * 2.0 * DASH_PI * 13.0) + 0.43 * kick * dx / distance
    let y = 0.61 * decay * dSin(release * 2.0 * DASH_PI * 17.0) + 0.43 * kick * dy / distance
    let strength = mPx(f.ctx.metrics, 6.5) * dMin(1.0, energy) / dMax(1.0, evaDistance(x, y))
    let slam = smoothstep(release / 0.025) * (1.0 - smoothstep((release - 0.035) / 0.185))
    let at = DashPoint(x: center.x + strength * x, y: center.y + strength * y)
    return AsukaX1Projection(origin: center, at: at, scale: 1.0 + 0.018 * slam)
}

private func asukaX1Wave(_ f: EVAFrame, _ body: AsukaSpritePose, _ mouth: DashPoint, _ release: Double, _ index: Int, _ energy: Double) -> AsukaX1Wave? {
    let pulse = asukaX1Pulses[index]
    let p = (release - pulse.delay) / pulse.duration
    guard p > 0.0 && p < 1.0 else { return nil }
    let fade = smoothstep(p / 0.045) * (1.0 - smoothstep((p - 0.60) / 0.40))
    let amplitude = pulse.strength * fade * energy
    guard amplitude > 0.008 else { return nil }

    // Sample the jaws at launch. Each ring keeps its own center as the face recoils.
    var origin = asukaX1MouthCenter(asukaX1FacePose(body, asukaX1ReleaseAt + pulse.delay))
    if let launch = asukaX1Camera(f, mouth, pulse.delay, energy) {
        origin = DashPoint(x: launch.at.x + (origin.x - launch.origin.x) * launch.scale,
                           y: launch.at.y + (origin.y - launch.origin.y) * launch.scale)
    }
    let farX = dMax(origin.x - f.screen.minX, f.screen.maxX - origin.x)
    let farY = dMax(origin.y - f.screen.minY, f.screen.maxY - origin.y)
    let maxRadius = evaDistance(farX, farY)
    let travel = pulse.quartWeight * evaQuart(p * pulse.quartSpan) + (1.0 - pulse.quartWeight) * p
    let width = mPx(f.ctx.metrics, dLerp(pulse.initialWidth, pulse.finalWidth, p))
    let aspectX = dLerp(1.04, 1.0, travel)
    let aspectY = dLerp(0.94, 1.0, travel)
    let wobble = 1.7 * p + 1.13 * toDouble(index)
    var contour: [DashPoint] = []
    for i in 0..<asukaX1WaveSamples {
        let a = 2.0 * DASH_PI * toDouble(i) / toDouble(asukaX1WaveSamples)
        let ripple = 1.0 + 0.011 * dSin(5.0 * a + wobble) + 0.007 * dCos(8.0 * a - wobble * 1.3)
        contour.append(DashPoint(x: dCos(a) * ripple * aspectX, y: dSin(a) * ripple * aspectY))
    }
    let radius = maxRadius * pulse.reach * travel
    return AsukaX1Wave(index: index, origin: origin, progress: p, maxRadius: maxRadius, radius: radius, width: width,
                       crestRadius: radius + width * 0.33, seamRadius: radius - width * 0.24,
                       pressure: fade * energy, amplitude: amplitude, contour: contour)
}

private func asukaX1WavePath(_ wave: AsukaX1Wave, _ radius: Double, _ first: Int = 0, _ samples: Int = asukaX1WaveSamples) -> DashPath {
    let path = DashPath()
    let r = dMax(0.0, radius)
    for i in 0..<samples {
        let v = wave.contour[(first + i) % asukaX1WaveSamples]
        let x = wave.origin.x + r * v.x
        let y = wave.origin.y + r * v.y
        if i == 0 {
            path.moveTo(x, y)
        } else {
            path.lineTo(x, y)
        }
    }
    if samples == asukaX1WaveSamples {
        path.close()
    }
    return path
}

// Once all four glass corners lie inside the inner contour the annulus is offscreen.
private func asukaX1BandOnGlass(_ wave: AsukaX1Wave, _ glass: DashRect, _ inner: Double) -> Bool {
    var prev = wave.contour[asukaX1WaveSamples - 1]
    for v in wave.contour {
        let nx = v.y - prev.y
        let ny = prev.x - v.x
        let x = nx >= 0.0 ? glass.maxX : glass.minX
        let y = ny >= 0.0 ? glass.maxY : glass.minY
        if (x - wave.origin.x) * nx + (y - wave.origin.y) * ny >= inner * (prev.x * nx + prev.y * ny) {
            return true
        }
        prev = v
    }
    return false
}

private func asukaX1Refract(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ wave: AsukaX1Wave,
                            _ camera: AsukaX1Projection?, _ inner: Double, _ outer: Double, _ shift: Double, _ scaleLimit: Double) {
    let m = f.ctx.metrics
    // A fixed pixel shift lets the front cross small lettering at the far edge of the glass.
    let bandMid = dMax((inner + outer) * 0.5, mPx(m, 92.0))
    let delta = dClamp(mPx(m, shift) * wave.pressure / bandMid, -scaleLimit, scaleLimit)
    guard outer > 0.0 && dAbs(delta) > 0.001 && asukaX1BandOnGlass(wave, f.screen, inner) else { return }
    let ring = asukaX1WavePath(wave, outer)
    ring.addPath(asukaX1WavePath(wave, inner))
    let lens = AsukaX1Projection(origin: wave.origin, at: wave.origin, scale: 1.0 + delta)
    c.save()
    c.clipPath(path: ring, evenOdd: true)
    c.fillRect(rect: f.screen, color: evaBlack)
    evaScene(c, f, g, 1.0, camera: camera, refraction: lens)
    c.restore()
}

private func asukaX1Blast(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ wave: AsukaX1Wave, _ release: Double) {
    if release < 0.18 {
        let flash = smoothstep(release / 0.018) * (1.0 - smoothstep((release - 0.025) / 0.155))
        c.drawRadialGradient(cx: wave.origin.x, cy: wave.origin.y, radius: wave.maxRadius * 1.08,
                             colors: [rgba(252.0, 249.0, 255.0, 0.45 * flash), rgba(231.0, 226.0, 255.0, 0.23 * flash),
                                      withAlpha(g.primary, 0.13 * flash), withAlpha(g.primary, 0.04 * flash)],
                             locations: [0.0, 0.24, 0.70, 1.0])
    }
    guard wave.progress < 0.72 else { return }
    let needles = DashPath()
    for i in 0..<18 {
        let v = wave.contour[(i * asukaX1WaveSamples / 18 + i % 2) % asukaX1WaveSamples]
        let tip = wave.radius * (0.96 + 0.035 * toDouble(i % 4))
        let length = tip * (0.20 + 0.055 * toDouble((i * 3) % 5))
        evaStreak(needles, wave.origin.x + (tip - length) * v.x, wave.origin.y + (tip - length) * v.y,
                  length * v.x, length * v.y, mLine(f.ctx.metrics, 1.05 + 0.32 * toDouble(i % 3)))
    }
    let air = wave.amplitude * (1.0 - smoothstep((wave.progress - 0.32) / 0.40))
    c.fillPath(path: needles, color: rgba(240.0, 239.0, 255.0, 0.53 * air))
}

private func asukaX1BezelSlam(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ wave: AsukaX1Wave) {
    let peak = wave.index == 0 ? 0.53 : 0.64
    let beat = 1.0 - smoothstep(dAbs(wave.progress - peak) / (wave.progress < peak ? 0.10 : 0.17))
    let alpha = dMin(0.24, 0.24 * wave.amplitude * beat)
    guard alpha > 0.003 else { return }
    let ink = mixColor(g.primary, g.coreWhite, wave.index == 0 ? 0.72 : 0.42)
    let strip = mPx(f.ctx.metrics, 2.8)
    for i in 0..<7 {
        let n = toDouble(i)
        let inset = (n + 0.5) * strip
        let rim = evaFramePath(f.stage.workRect.insetBy(dx: inset, dy: inset))
        c.strokePath(path: rim, color: withAlpha(ink, alpha * (1.0 - smoothstep(n / 7.0))), lineWidth: strip)
    }
}

private func asukaX1Wavefront(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ wave: AsukaX1Wave) {
    let m = f.ctx.metrics
    let a = wave.amplitude
    let r = wave.crestRadius
    let crest = asukaX1WavePath(wave, r)
    let seam = asukaX1WavePath(wave, wave.seamRadius)
    c.strokePath(path: seam, color: rgba(223.0, 224.0, 246.0, 0.15 * a), lineWidth: wave.width * 0.52)
    if wave.index == 0 {
        c.strokePath(path: seam, color: rgba(240.0, 238.0, 255.0, 0.08 * a), lineWidth: wave.width * 0.18)
        c.strokePath(path: seam, color: rgba(240.0, 238.0, 255.0, 0.11 * a), lineWidth: mLine(m, 2.6))
    }
    c.strokePath(path: asukaX1WavePath(wave, r - mPx(m, 5.0)), color: withAlpha(g.primary, 0.42 * a), lineWidth: mLine(m, 2.2))
    c.strokePath(path: asukaX1WavePath(wave, r + mPx(m, 4.0)), color: withAlpha(g.secondary, 0.32 * a), lineWidth: mLine(m, 1.55))
    c.strokePath(path: crest, color: rgba(248.0, 245.0, 255.0, 0.78 * a), lineWidth: mLine(m, 2.8 - 0.95 * wave.progress))
    for i in 0..<7 {
        let start = (i * 7 + wave.index * 3) % asukaX1WaveSamples
        let v = wave.contour[start]
        let forward = dClamp((v.y - v.x) * 0.70, 0.0, 1.0)
        let radius = r - wave.width * (0.20 + 0.12 * toDouble(i % 3))
        let slip = asukaX1WavePath(wave, radius, start, 3 + i % 3)
        c.strokePath(path: slip, color: rgba(236.0, 237.0, 255.0, (0.22 + 0.30 * forward) * a), lineWidth: mLine(m, 1.9))
    }
    if wave.index < 2 && wave.progress >= 0.42 && wave.progress < 0.95 {
        asukaX1BezelSlam(c, f, g, wave)
    }
}

private func asukaX1ClipOutMap(_ c: DashCanvas, _ f: EVAFrame) {
    // The navigation widget clips its sliding tile to this physical rectangle.
    let glass = evaFramePath(f.screen)
    glass.addRect(evaNavViewportSlot(f).rect)
    c.clipPath(path: glass, evenOdd: true)
}

private func asukaX1RoarScene(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ release: Double) {
    let portrait = evaPortraitRect(f, g, 1.0)
    if portrait.height <= 0.0 {
        evaScene(c, f, g, 1.0)
        return
    }
    let energy = 0.40 + 0.65 * evaEnergy(f)
    let body = asukaX1Pose(portrait, 0.0)
    let mouth = asukaX1MouthCenter(asukaX1FacePose(body, asukaX1ReleaseAt))
    let camera = asukaX1Camera(f, mouth, release, energy)
    if camera != nil {
        c.fillRect(rect: f.screen, color: evaBlack)
    }
    evaScene(c, f, g, 1.0, camera: camera)
    var waves: [AsukaX1Wave] = []
    for i in 0..<asukaX1Pulses.count {
        if let wave = asukaX1Wave(f, body, mouth, release, i, energy) {
            waves.append(wave)
        }
    }
    guard waves.count > 0 else { return }
    c.save()
    c.clipRect(rect: f.screen)
    if f.mapMix > 0.015 {
        asukaX1ClipOutMap(c, f)
    }
    for wave in waves {
        let outer = wave.crestRadius
        let inner = outer - wave.width
        if wave.index == 0 {
            asukaX1Refract(c, f, g, wave, camera, wave.seamRadius, outer, 9.5, 0.085)
            asukaX1Refract(c, f, g, wave, camera, inner, wave.seamRadius, -4.5, 0.042)
        } else if wave.index == 1 {
            let surge = smoothstep((release - 0.14) / 0.035)
            asukaX1Refract(c, f, g, wave, camera, inner, outer, 6.8 * surge, 0.062)
        }
    }
    for wave in waves {
        if wave.index == 0 {
            asukaX1Blast(c, f, g, wave, release)
        }
        asukaX1Wavefront(c, f, g, wave)
    }
    c.restore()
}

private func evaArmor(_ c: DashCanvas, _ name: String, _ pose: AsukaSpritePose, _ nitro: Double) {
    asukaSpriteDraw(c, name, pose)
    c.clearShadow()
    if nitro > 0.0 {
        asukaSpriteDraw(c, name, pose, 0.28 * nitro, true)
    }
}

private func evaUnit01(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ rect: DashRect, _ spin: Double, _ nitro: Double) {
    let pose = asukaX1Pose(rect, spin)
    evaLanceWings(c, f, g, pose)
    evaArmor(c, "eva_stage_x1", pose, nitro)
    let energy = evaEnergy(f)
    let pulse = dLerp(energy * (0.73 + 0.15 * dSin(f.ctx.now * 4.2)), 1.0, nitro)
    if nitro > 0.0 {
        asukaSpriteGlow(c, pose, 370.0, 92.0, 50.0, g.secondary, 0.75 * nitro)
        asukaSpriteGlow(c, pose, 79.0, 504.0, 40.0, g.secondary, 0.67 * nitro)
    }
    let elapsed = f.ground?.elapsed ?? 0.0
    let pressure = f.ground?.pressure ?? 0.0
    asukaGroundTreadLip(c, pose, asukaGroundFar, elapsed, pressure)
    asukaGroundTreadLip(c, pose, asukaGroundNear, elapsed, pressure)
    let phase = dRem(elapsed, asukaX1BreathPeriod)
    asukaX1Face(c, pose, phase, energy, g, f.ground?.roarRelease, nitro)
    evaWeaponLight(c, pose, false, pulse)
}


// Both spark axes originate on the painted blade and follow its axial breathing and rotation.
private func evaWeaponLight(_ c: DashCanvas, _ pose: AsukaSpritePose, _ beast: Bool, _ pulse: Double) {
    let x = beast ? 10.0 : 230.0
    let y = beast ? 544.0 : 8.0
    let length = pose.h * (beast ? 0.134 : 0.088) * (0.65 + 0.55 * pulse)
    let vx = (beast ? -0.978 : 0.39) * length
    let vy = (beast ? 0.209 : -0.92) * length
    let center = asukaSpritePoint(pose, x, y)
    let along = asukaSpritePoint(pose, x + vx, y + vy)
    let across = asukaSpritePoint(pose, x - vy, y + vx)
    let ax = along.x - center.x
    let ay = along.y - center.y
    let bx = across.x - center.x
    let by = across.y - center.y
    let color = beast ? rgba(255.0, 167.0, 52.0) : rgba(255.0, 77.0, 99.0)
    let size = length * pose.unit
    c.drawRadialGlow(cx: center.x, cy: center.y, radius: size * 0.68, innerColor: withAlpha(color, 0.86), outerColor: withAlpha(color, 0.0))
    let star = DashPath()
    let tail = beast ? 0.36 : 0.72
    evaStreak(star, center.x - ax * tail, center.y - ay * tail, ax * 1.45, ay * 1.45, size * 0.085)
    evaStreak(star, center.x - bx * 0.18, center.y - by * 0.18, bx * 0.56, by * 0.56, size * 0.055)
    c.fillPath(path: star, color: rgba(255.0, 244.0, 209.0))
    c.fillCircle(cx: center.x, cy: center.y, radius: size * 0.041, color: rgba(255.0, 248.0, 232.0))
}

// The honeycomb is fixed in cockpit space. Batch cells of similar intensity into eight cached paths.
private func evaHoneycomb() -> [DashPath] {
    var layers: [DashPath] = []
    while layers.count < 8 {
        layers.append(DashPath())
    }
    for col in -12...12 {
        for row in -11...11 {
            let x = toDouble(col) * 33.0
            let y = (toDouble(row) + (col % 2 == 0 ? 0.0 : 0.5)) * 38.105
            let falloff = dMax(0.0, 1.0 - evaDistance(x, y) / 375.0)
            if falloff > 0.0 {
                layers[iClamp(floorInt(8.0 * falloff * falloff), 0, 7)].addPath(evaPolygon(x, y, 22.0, 6, 0.0))
            }
        }
    }
    return layers
}

private let evaCells = evaHoneycomb()

// Authored in a 400-unit square anchored to the original pose. The stage hardware and portrait are drawn above it.
private struct EVAImpact {
    let field: DashPath
    let cuts: DashPath
    let cores: DashPath
}

private func evaStreak(_ p: DashPath, _ x: Double, _ y: Double, _ dx: Double, _ dy: Double, _ half: Double) {
    let k = half / dMax(1.0, evaDistance(dx, dy))
    let nx = -dy * k
    let ny = dx * k
    p.moveTo(x, y)
    p.lineTo(x + dx * 0.28 + nx, y + dy * 0.28 + ny)
    p.lineTo(x + dx, y + dy)
    p.lineTo(x + dx * 0.40 - nx * 0.57, y + dy * 0.40 - ny * 0.57)
    p.close()
}

private func evaLanceField() -> EVAImpact {
    let field = DashPath()
    field.moveTo(-214.0, 248.0)
    field.lineTo(-162.0, 87.0)
    field.lineTo(-170.0, 139.0)
    field.lineTo(-111.0, -45.0)
    field.lineTo(-127.0, -13.0)
    field.lineTo(-45.0, -266.0)
    field.lineTo(-73.0, -109.0)
    field.lineTo(-57.0, -128.0)
    field.lineTo(-117.0, 69.0)
    field.lineTo(-94.0, 38.0)
    field.lineTo(-153.0, 228.0)
    field.close()
    field.moveTo(-11.0, 217.0)
    field.lineTo(97.0, -36.0)
    field.lineTo(82.0, 27.0)
    field.lineTo(188.0, -217.0)
    field.lineTo(145.0, -73.0)
    field.lineTo(165.0, -100.0)
    field.lineTo(45.0, 157.0)
    field.lineTo(59.0, 105.0)
    field.close()
    evaStreak(field, -543.0, -235.0, 392.0, 176.0, 39.0)
    evaStreak(field, -479.0, -142.0, 302.0, 98.0, 17.0)
    evaStreak(field, -439.0, 239.0, 293.0, -124.0, 32.0)
    evaStreak(field, 491.0, -279.0, -352.0, 199.0, 48.0)
    evaStreak(field, 446.0, -155.0, -305.0, 106.0, 27.0)
    evaStreak(field, 399.0, 221.0, -209.0, -128.0, 19.0)
    let cuts = DashPath()
    evaStreak(cuts, -205.0, 209.0, 79.0, -241.0, 8.0)
    evaStreak(cuts, -111.0, -48.0, 62.0, -218.0, 6.0)
    evaStreak(cuts, 64.0, 59.0, 80.0, -189.0, 5.0)
    evaStreak(cuts, 150.0, -86.0, 60.0, -145.0, 3.0)
    evaStreak(cuts, -450.0, -189.0, 201.0, 84.0, 8.5)
    evaStreak(cuts, 429.0, -228.0, -175.0, 94.0, 10.0)
    evaStreak(cuts, -342.0, 200.0, 115.0, -51.0, 6.5)
    let cores = DashPath()
    evaStreak(cores, -186.0, 154.0, 37.0, -117.0, 2.3)
    evaStreak(cores, -87.0, -131.0, 25.0, -90.0, 2.1)
    evaStreak(cores, 108.0, -47.0, 29.0, -69.0, 1.8)
    return EVAImpact(field: field, cuts: cuts, cores: cores)
}

private func evaBladeField() -> EVAImpact {
    let field = DashPath()
    field.moveTo(-408.0, 103.0)
    field.quadTo(-177.0, -15.0, 12.0, -28.0)
    field.quadTo(176.0, -53.0, 338.0, -169.0)
    field.quadTo(246.0, -70.0, 145.0, -24.0)
    field.lineTo(202.0, -43.0)
    field.quadTo(102.0, 2.0, -28.0, 21.0)
    field.lineTo(28.0, 8.0)
    field.quadTo(-153.0, 38.0, -408.0, 103.0)
    field.close()
    field.moveTo(19.0, 219.0)
    field.lineTo(107.0, 55.0)
    field.lineTo(92.0, 97.0)
    field.lineTo(221.0, -155.0)
    field.lineTo(188.0, -63.0)
    field.lineTo(218.0, -98.0)
    field.lineTo(92.0, 141.0)
    field.lineTo(108.0, 91.0)
    field.close()
    evaStreak(field, -532.0, -94.0, 370.0, 93.0, 29.0)
    evaStreak(field, -499.0, -171.0, 318.0, 118.0, 13.0)
    evaStreak(field, -452.0, 233.0, 295.0, -115.0, 34.0)
    evaStreak(field, 483.0, -242.0, -280.0, 109.0, 32.0)
    evaStreak(field, 457.0, 167.0, -314.0, -106.0, 37.0)
    evaStreak(field, 456.0, 220.0, -268.0, -117.0, 13.0)
    let cuts = DashPath()
    cuts.moveTo(-337.0, 78.0)
    cuts.quadTo(-215.0, 29.0, -81.0, 10.0)
    cuts.quadTo(-199.0, 39.0, -337.0, 78.0)
    cuts.close()
    cuts.moveTo(102.0, -27.0)
    cuts.quadTo(214.0, -63.0, 287.0, -125.0)
    cuts.quadTo(203.0, -43.0, 102.0, -27.0)
    cuts.close()
    evaStreak(cuts, 70.0, 150.0, 76.0, -148.0, 6.5)
    evaStreak(cuts, 164.0, -44.0, 49.0, -101.0, 3.6)
    evaStreak(cuts, -470.0, -86.0, 181.0, 50.0, 7.0)
    evaStreak(cuts, -409.0, 211.0, 132.0, -52.0, 6.5)
    evaStreak(cuts, 402.0, 145.0, -163.0, -55.0, 9.0)
    let cores = DashPath()
    evaStreak(cores, -161.0, 28.0, -116.0, 35.0, 2.2)
    evaStreak(cores, 199.0, -63.0, 56.0, -36.0, 2.3)
    evaStreak(cores, 125.0, 44.0, 31.0, -60.0, 2.0)
    return EVAImpact(field: field, cuts: cuts, cores: cores)
}

private let evaLanceImpact = evaLanceField()
private let evaBladeImpact = evaBladeField()

private func evaCutMarks() -> DashPath {
    let path = DashPath()
    for i in 0..<4 {
        let step = toDouble(i) * 12.0
        path.moveTo(-476.0 + step, -208.0)
        path.lineTo(-402.0 + step, -121.0)
        path.moveTo(331.0 + step, -219.0)
        path.lineTo(283.0 + step, -90.0)
        path.moveTo(-350.0 + step, 223.0)
        path.lineTo(-304.0 + step, 124.0)
        path.moveTo(285.0 + step, 158.0)
        path.lineTo(333.0 + step, 82.0)
    }
    return path
}

private let evaImpactCuts = evaCutMarks()

private func evaEnergy(_ f: EVAFrame) -> Double {
    let fx = f.ctx.fx
    return 0.62 + 0.38 * dClamp(0.35 * fx.speedFrac + 0.65 * dMax(fx.loadOutFrac, fx.loadRegenFrac), 0.0, 1.0)
}

private func evaImpactField(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ rect: DashRect) {
    guard rect.height > 0.0 else { return }
    let beast = g.kind == AsukaStage.X2
    let art = beast ? evaBladeImpact : evaLanceImpact
    let energy = evaEnergy(f)
    let bright = beast ? rgba(255.0, 61.0, 22.0) : rgba(155.0, 55.0, 255.0)
    let accent = beast ? rgba(255.0, 154.0, 35.0) : rgba(189.0, 255.0, 47.0)
    let unit = rect.height / 400.0
    c.save()
    c.translate(dx: rect.midX, dy: rect.midY)
    c.scale(sx: unit, sy: unit)
    c.save()
    c.clipPath(path: art.field)
    c.fillLinearGradient(rect: DashRect(x: -560.0, y: -292.0, width: 1100.0, height: 560.0),
                         x1: beast ? 294.0 : -167.0, y1: beast ? -152.0 : 190.0,
                         x2: beast ? -325.0 : 1.0, y2: beast ? 88.0 : -240.0,
                         colors: [withAlpha(bright, 0.69), withAlpha(g.bgGlow, 0.84), withAlpha(bright, 0.97), withAlpha(accent, energy)],
                         locations: [0.0, 0.37, 0.67, 1.0])
    c.strokePath(path: evaImpactCuts, color: withAlpha(evaBlack, 0.73), lineWidth: 4.2)
    c.restore()
    c.fillPath(path: art.cuts, color: withAlpha(accent, energy))
    c.fillPath(path: art.cores, color: withAlpha(g.coreWhite, 0.74))
    let sparks = DashPath()
    for i in 0..<13 {
        let phase = dRem(f.ctx.now * (beast ? 0.65 : 0.48) + toDouble(i) * 0.618, 1.0)
        let stretch = dSin(phase * DASH_PI) * energy
        let length = (23.0 + toDouble((i * 17) % 48)) * stretch
        let x = beast ? 320.0 - phase * 650.0 : -262.0 + toDouble((i * 67) % 388) + phase * 112.0
        let y = beast ? -152.0 + toDouble((i * 37) % 238) + phase * 118.0 : 242.0 - phase * 492.0
        evaStreak(sparks, x, y, beast ? -length : length * 0.29, beast ? length * 0.23 : -length,
                        (1.4 + toDouble(i % 3) * 1.1) * stretch)
    }
    c.fillPath(path: sparks, color: withAlpha(accent, 0.80))
    c.restore()
}

// Authored outlines use local engineering coordinates. Rotated hardware projects each
// vertex, so the same paths work on both canvases without a rotating graphics state.
private func evaContour(_ xy: [Double], _ closed: Bool = true, _ angle: Double = 0.0) -> DashPath {
    let path = DashPath()
    let cs = dCos(angle)
    let sn = dSin(angle)
    var i = 0
    while i + 1 < xy.count {
        let x = xy[i] * cs - xy[i + 1] * sn
        let y = xy[i] * sn + xy[i + 1] * cs
        if i == 0 {
            path.moveTo(x, y)
        } else {
            path.lineTo(x, y)
        }
        i += 2
    }
    if closed {
        path.close()
    }
    return path
}

private func evaFramePath(_ box: DashRect) -> DashPath {
    let path = DashPath()
    path.addRect(box)
    return path
}

// Two steel chords, transverse ties and diagonal braces follow the lean of the frame.
private func evaTruss(_ c: DashCanvas, _ x: Double, _ y: Double, _ endX: Double, _ endY: Double,
                            _ width: Double, _ bays: Int, _ ink: DashColor) {
    let face = evaContour([x, y, x + width, y, endX + width, endY, endX, endY])
    c.fillPath(path: face, color: withAlpha(evaBlack, 0.75))
    c.strokePath(path: face, color: withAlpha(ink, 0.60), lineWidth: 1.6)
    let web = DashPath()
    for i in 0..<bays {
        let u = toDouble(i) / toDouble(bays)
        let v = toDouble(i + 1) / toDouble(bays)
        let left = dLerp(x, endX, u)
        let next = dLerp(x, endX, v)
        let row = dLerp(y, endY, u)
        web.moveTo(left, row)
        web.lineTo(left + width, row)
        web.lineTo(next, dLerp(y, endY, v))
    }
    c.strokePath(path: web, color: withAlpha(ink, 0.48), lineWidth: 1.3)
}

private let evaJaw = evaContour([0.0, -10.0, 17.0, -10.0, 29.0, -18.0, 40.0, -13.0, 26.0, -2.0, 17.0, -3.0,
                                             17.0, 3.0, 26.0, 2.0, 40.0, 13.0, 29.0, 18.0, 17.0, 10.0, 0.0, 10.0])
private func evaJawAt(_ c: DashCanvas, _ x: Double, _ y: Double, _ direction: Double, _ travel: Double,
                            _ frame: DashColor, _ pin: DashColor) {
    c.save()
    c.translate(dx: x, dy: y)
    c.scale(sx: direction, sy: 1.0)
    c.fillRect(rect: DashRect(x: -12.0, y: -5.0, width: 18.0 + travel, height: 10.0), color: withAlpha(frame, 0.58))
    c.translate(dx: travel, dy: 0.0)
    c.fillPath(path: evaJaw, color: mixColor(evaBlack, frame, 0.22))
    c.strokePath(path: evaJaw, color: withAlpha(frame, 0.83), lineWidth: 1.5)
    c.fillCircle(cx: 12.0, cy: 0.0, radius: 3.0, color: pin)
    c.restore()
}


private func evaBrokenRacks(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette) {
    let sway = 1.7 * dSin(f.ctx.now * 2.7) * evaEnergy(f)
    evaTruss(c, -153.0 + sway, 43.0, -113.0, 336.0, 16.0, 14, g.primary)
    evaTruss(c, 138.0 - sway, 53.0, 100.0, 342.0, 16.0, 13, g.primary)
    evaJawAt(c, -143.0, 151.0 - sway, 1.0, 9.0, g.primary, g.danger)
    evaJawAt(c, 139.0, 181.0 + sway, -1.0, 6.0, g.primary, g.danger)
    let broken = evaContour([-96.0, 143.0, -86.0, 137.0, -81.0, 139.0, -87.0, 146.0,
                                   -84.0, 149.0, -91.0, 152.0])
    c.fillPath(path: broken, color: withAlpha(g.secondary, 0.75))
}

// Both layers emerge from the painted pauldrons. The lock graduations follow the
// painted spear from its tip to the near hand, using the same sole pivot as the body.
private func evaLanceWings(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ pose: AsukaSpritePose) {
    let light = evaEnergy(f) * (0.76 + 0.19 * dSin(f.ctx.now * 2.4))
    c.save()
    c.clipRect(rect: f.portraitLane)
    for side in 0..<2 {
        let sign = side == 0 ? -1.0 : 1.0
        let shoulder = asukaSpritePoint(pose, side == 0 ? 196.0 : 396.0, side == 0 ? 362.0 : 291.0)
        let u = pose.unit
        c.save()
        c.translate(dx: shoulder.x, dy: shoulder.y)
        c.scale(sx: sign * u, sy: u)
        let reach = side == 0 ? 285.0 : 358.0
        let lift = side == 0 ? 244.0 : 212.0
        let wing = evaContour([0.0, 0.0, 76.0, -126.0, reach, -lift, reach - 48.0, -lift + 58.0, 133.0, -42.0, 67.0, -45.0])
        c.fillPath(path: wing, color: withAlpha(g.primary, light * 0.38))
        c.strokePath(path: wing, color: withAlpha(g.secondary, light), lineWidth: 4.3)
        let blade = evaContour([14.0, 21.0, 113.0, -36.0, reach - 12.0, -lift + 89.0, 164.0, -19.0, 99.0, -14.0])
        c.fillPath(path: blade, color: withAlpha(g.secondary, light * 0.45))
        c.strokePath(path: blade, color: withAlpha(g.primary, light), lineWidth: 3.5)
        c.restore()
    }
    let ruler = DashPath()
    for i in 0..<22 {
        let u = toDouble(i) / 21.0
        let x = dLerp(211.0, 50.0, u)
        let y = dLerp(20.0, 762.0, u)
        let tick = i % 5 == 0 ? 18.0 : 8.0
        let a = asukaSpritePoint(pose, x, y)
        let b = asukaSpritePoint(pose, x - tick, y - tick * 0.217)
        ruler.moveTo(a.x, a.y)
        ruler.lineTo(b.x, b.y)
    }
    c.strokePath(path: ruler, color: withAlpha(g.danger, 0.69), lineWidth: mLine(f.ctx.metrics, 1.5))
    c.restore()
}

// Each ejected pin has a steel piston, a bevelled case, three vents and a green latch.


private func evaStageHardware(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ portrait: DashRect) {
    // D's original reticle stays on its original full-screen background plane.
    guard g.kind != AsukaStage.D && portrait.height > 0.0 else { return }
    let lane = f.portraitLane
    let bottom = dMin(f.footerY, lane.maxY)
    let unit = dMin(lane.width / 320.0, (bottom - lane.minY) / 360.0)
    guard unit > 0.0 else { return }
    c.save()
    c.clipRect(rect: lane)
    let cx = dClamp(portrait.midX, lane.minX + 160.0 * unit, lane.maxX - 160.0 * unit)
    c.translate(dx: cx, dy: (lane.minY + bottom - 360.0 * unit) * 0.5)
    c.scale(sx: unit, sy: unit)
    evaBrokenRacks(c, f, g)
    c.restore()
}

private func evaBackdrop(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ rect: DashRect, _ lite: Bool) {
    let centerX = rect.midX
    let mech = g.kind == AsukaStage.X1 || g.kind == AsukaStage.X2
    let m = f.ctx.metrics
    let t = f.ctx.now
    let w = f.screen.width
    let h = f.screen.height
    let sport = g.kind == AsukaStage.S
    let alert = sport || g.kind == AsukaStage.X2
    c.fillRect(rect: f.screen, color: evaBlack)
    if sport {
        let pulse = 0.60 + 0.08 * dSin(t * 2.8)
        c.drawRadialGradient(cx: centerX, cy: f.heroY, radius: mPx(m, 455.0),
                             colors: [withAlpha(g.bgGlow, pulse), withAlpha(g.bgGlow, pulse * 0.35), withAlpha(evaBlack, 0.0)],
                             locations: [0.0, 0.52, 1.0])
    } else {
        c.drawRadialGradient(cx: centerX, cy: f.heroY, radius: mPx(m, 470.0),
                             colors: [withAlpha(g.bgGlow, 0.72 + 0.08 * dSin(t * 2.8)), withAlpha(g.bgGlow, 0.42), withAlpha(g.bgGlow, 0.0)],
                             locations: [0.0, 0.48, 1.0])
    }
    if alert {
        let edge = mWx(m, 145.0)
        let edgeAlpha = sport ? 0.14 + 0.04 * dSin(t * 6.5) : 0.20 + 0.08 * dSin(t * 4.0)
        let glow = withAlpha(g.danger, edgeAlpha)
        let clear = withAlpha(g.danger, 0.0)
        c.fillLinearGradient(rect: DashRect(x: 0.0, y: 0.0, width: edge, height: h),
                             x1: 0.0, y1: 0.0, x2: edge, y2: 0.0, colors: [glow, clear])
        c.fillLinearGradient(rect: DashRect(x: w - edge, y: 0.0, width: edge, height: h),
                             x1: w - edge, y1: 0.0, x2: w, y2: 0.0, colors: [clear, glow])
    }
    if lite {
        return
    }
    let grid = DashPath()
    let step = mPx(m, 32.0)
    var x = 0.0
    while x <= w {
        grid.moveTo(x, 0.0)
        grid.lineTo(x, h)
        x += step
    }
    var y = 0.0
    while y <= h {
        grid.moveTo(0.0, y)
        grid.lineTo(w, y)
        y += step
    }
    let gridAlpha = (0.048 + 0.02 * dSin(t * 1.3)) * (g.kind == AsukaStage.D ? 1.0 : 0.35)
    c.strokePath(path: grid, color: withAlpha(g.secondary, gridAlpha), lineWidth: mPx(m, 0.85))
    if mech {
        evaImpactField(c, f, g, rect)
    } else if sport {
        for i in 0..<3 {
            let span = w + h
            let bx = dRem(t * mPx(m, 14.0) + (f.ctx.fx.warpPhase + toDouble(i)) * span / 3.0, span) - h * 0.55
            let bw = mPx(m, 38.0)
            c.drawLine(x1: bx, y1: h, x2: bx + h * 0.62, y2: 0.0, color: withAlpha(g.primary, 0.085), width: bw)
        }
    }
    if g.kind == AsukaStage.D {
        c.save()
        c.translate(dx: centerX, dy: f.heroY)
        c.scale(sx: m.geomScale, sy: m.geomScale)
        for i in 0..<8 {
            c.strokePath(path: evaCells[i], color: withAlpha(g.primary, 0.032 + toDouble(i) * 0.026), lineWidth: 0.92)
        }
        evaReticle(c, g, t, m)
        c.restore()
    }
    if mech {
        let deckLeft = f.deck.midX < f.pocket.midX
        let leftEnd = (deckLeft ? f.deck.maxX : f.pocket.maxX) + mWx(m, 27.0)
        let rightStart = (deckLeft ? f.pocket.minX : f.deck.minX) - mWx(m, 27.0)
        let ink = withAlpha(evaBlack, 0.70)
        let middle = withAlpha(evaBlack, 0.45)
        let clear = withAlpha(evaBlack, 0.0)
        c.fillLinearGradient(rect: DashRect(x: 0.0, y: 0.0, width: leftEnd, height: h),
                             x1: 0.0, y1: 0.0, x2: leftEnd, y2: 0.0, colors: [ink, middle, clear], locations: [0.0, 0.60, 1.0])
        c.fillLinearGradient(rect: DashRect(x: rightStart, y: 0.0, width: w - rightStart, height: h),
                             x1: rightStart, y1: 0.0, x2: w, y2: 0.0, colors: [clear, middle, ink], locations: [0.0, 0.38, 1.0])
    }
    if g.kind == AsukaStage.A || g.kind == AsukaStage.E {
        let line = mLine(m, g.kind == AsukaStage.A ? 1.4 : 2.6)
        for edge in 0..<2 {
            let y = edge == 0 ? 0.0 : h - line
            let track = DashRect(x: 0.0, y: y, width: w, height: line)
            if g.kind == AsukaStage.A {
                c.fillRect(rect: track, color: withAlpha(g.primary, 0.64 + 0.10 * dSin(t * 0.8)))
            } else {
                let pitch = mWx(m, 34.0)
                var x = -pitch + dRem(t * mWx(m, 8.0), pitch)
                if edge == 1 {
                    x = -pitch - x
                }
                c.fillRect(rect: track, color: withAlpha(g.primary, 0.22))
                while x < w {
                    c.fillRect(rect: DashRect(x: x, y: y, width: pitch * 0.74, height: line), color: withAlpha(g.primary, 0.84))
                    x += pitch
                }
            }
        }
        return
    }
    let rail = mHy(m, mech ? 9.5 : (alert ? 7.0 : 5.5))
    let rate = g.kind == AsukaStage.X2 ? 76.0 : (alert ? 48.0 : 22.0)
    let scroll = mWx(m, t * rate)
    evaStripe(c, DashRect(x: 0.0, y: 0.0, width: w, height: rail), withAlpha(g.primary, 0.88), mWx(m, 18.0), scroll)
    evaStripe(c, DashRect(x: 0.0, y: h - rail, width: w, height: rail), withAlpha(g.primary, 0.90), mWx(m, 18.0), -scroll)
    if mech {
        let accent = g.kind == AsukaStage.X2 ? g.danger : g.secondary
        let corner = w * 0.24
        evaStripe(c, DashRect(x: 0.0, y: 0.0, width: corner, height: rail), accent, mWx(m, 18.0), scroll)
        evaStripe(c, DashRect(x: w - corner, y: h - rail, width: corner, height: rail), accent, mWx(m, 18.0), -scroll)
    }
}

private func evaReticle(_ c: DashCanvas, _ g: AsukaStagePalette, _ t: Double, _ m: DashScaleMetrics) {
    let rot = dRem(t * 0.50, 2.0 * DASH_PI)
    let sweep = dRem(t * (0.50 * 2.2 + 0.55), 2.0 * DASH_PI)
    for i in 0..<18 {
        let a = sweep - toDouble(i) * 0.048
        let tri = DashPath()
        tri.moveTo(0.0, 0.0)
        tri.lineTo(176.0 * dCos(a), 176.0 * dSin(a))
        tri.lineTo(176.0 * dCos(a - 0.049), 176.0 * dSin(a - 0.049))
        tri.close()
        c.fillPath(path: tri, color: withAlpha(g.secondary, 0.14 * (1.0 - toDouble(i) / 18.0)))
    }
    c.drawLine(x1: 0.0, y1: 0.0, x2: 180.0 * dCos(sweep), y2: 180.0 * dSin(sweep),
               color: withAlpha(g.secondary, 0.59), width: mLine(m, 1.6) / m.geomScale)
    let ticks = DashPath()
    for i in 0..<72 {
        let a = rot + toDouble(i) * DASH_PI / 36.0
        let r = i % 6 == 0 ? 173.0 : 181.0
        ticks.moveTo(r * dCos(a), r * dSin(a))
        ticks.lineTo(186.0 * dCos(a), 186.0 * dSin(a))
    }
    c.strokePath(path: ticks, color: withAlpha(g.primary, 0.64), lineWidth: mLine(m, 1.6) / m.geomScale)
    for i in 0..<4 {
        let angle = -rot * 0.65 * 180.0 / DASH_PI + 90.0 * toDouble(i)
        c.drawArc(cx: 0.0, cy: 0.0, radius: 196.0, startDeg: angle, endDeg: angle + 52.0,
                  color: withAlpha(g.primary, 0.22), lineWidth: 10.0, cap: DashLineCap.butt)
        c.drawArc(cx: 0.0, cy: 0.0, radius: 196.0, startDeg: angle, endDeg: angle + 52.0,
                  color: withAlpha(g.primary, 0.86), lineWidth: 4.4, cap: DashLineCap.butt)
    }
    let outer = evaPolygon(0.0, 0.0, 168.0, 8, rot + DASH_PI / 8.0)
    c.strokePath(path: outer, color: withAlpha(g.primary, 0.30), lineWidth: 11.5)
    c.strokePath(path: outer, color: withAlpha(g.primary, 0.98), lineWidth: 3.8)
    c.strokePath(path: outer, color: withAlpha(g.coreWhite, 0.92), lineWidth: 1.65)
    let innerOct = evaPolygon(0.0, 0.0, 150.0, 8, -rot * 0.73)
    c.strokePath(path: innerOct, color: withAlpha(g.secondary, 0.22), lineWidth: 6.0)
    c.strokePath(path: innerOct, color: withAlpha(g.secondary, 0.86), lineWidth: 2.3)
}

private func evaSignalColor(_ g: AsukaStagePalette, _ frac: Double) -> DashColor {
    return frac > 0.78 ? g.danger : (frac > 0.44 ? g.primary : g.secondary)
}

// Glass reservoirs share a continuous fluid surface. The last bright edge always
// ends at the signal value, including the empty and fully charged endpoints.
private func evaReservoir(_ c: DashCanvas, _ m: DashScaleMetrics, _ box: DashRect, _ fraction: Double,
                                _ ink: DashColor, _ surface: DashColor, _ ticks: Int, _ bevel: Double, _ alpha: Double, _ tickDepth: Double = 0.48) {
    let x = box.x
    let y = box.y
    let end = box.maxX
    let base = box.maxY
    let tube = evaContour([x + bevel, y, end - bevel, y, end, y + bevel, end, base - bevel,
                                end - bevel, base, x + bevel, base, x, base - bevel, x, y + bevel])
    c.fillPath(path: tube, color: withAlpha(ink, 0.10 * alpha))
    c.save()
    c.clipPath(path: tube)
    let line = mLine(m, 1.5)
    let fluid = box.insetBy(dx: line * 1.6, dy: line * 1.6)
    let w = dMax(0.0, fluid.width * dClamp(fraction, 0.0, 1.0))
    if w > 0.0 && fluid.height > 0.0 {
        let fill = DashRect(x: fluid.x, y: fluid.y, width: w, height: fluid.height)
        c.fillLinearGradient(rect: fill, x1: fill.x, y1: fill.midY, x2: fill.maxX, y2: fill.midY,
                             colors: [withAlpha(ink, 0.42 * alpha), withAlpha(ink, 0.90 * alpha), withAlpha(surface, alpha)], locations: [0.0, 0.84, 1.0])
    }
    let scale = DashPath()
    for i in 0..<ticks {
        let tx = x + box.width * toDouble(i + 1) / toDouble(ticks + 1)
        scale.moveTo(tx, y + line)
        scale.lineTo(tx, y + box.height * tickDepth)
    }
    c.strokePath(path: scale, color: withAlpha(surface, 0.74 * alpha), lineWidth: line)
    c.restore()
    c.strokePath(path: tube, color: withAlpha(ink, 0.76 * alpha), lineWidth: line)
}

private func evaDiamond(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double) -> DashPath {
    return evaContour([x - rx, y, x, y - ry, x + rx, y, x, y + ry])
}

private func evaHeaderTrack(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect,
                                  _ sync: Double, _ alpha: Double) {
    let m = f.ctx.metrics
    let line = mLine(m, 1.5)
    let y = box.y
    let h = box.height
    if g.kind == AsukaStage.A {
        let scale = DashPath()
        scale.moveTo(box.x, box.maxY)
        scale.lineTo(box.maxX, box.maxY)
        for i in 0...24 {
            let tx = box.x + toDouble(i) * box.width / 24.0
            scale.moveTo(tx, box.maxY)
            scale.lineTo(tx, box.maxY - h * (i % 6 == 0 ? 0.82 : 0.38))
        }
        c.strokePath(path: scale, color: withAlpha(g.primary, 0.83 * alpha), lineWidth: line)
        let radius = h * 0.39
        c.fillPath(path: evaDiamond(box.x + radius + sync * (box.width - 2.0 * radius), box.maxY, radius, radius),
                   color: withAlpha(g.secondary, alpha))
        return
    }
    if g.kind == AsukaStage.E {
        evaReservoir(c, m, box, sync, g.primary, g.coreWhite, 0, h * 0.35, alpha)
        return
    }
    let step = box.width / 18.0
    for i in 0..<18 {
        let x = box.x + toDouble(i) * step
        let frac = toDouble(i) / 18.0
        let lit = i < roundInt(sync * 18.0)
        let tile: DashPath
        let color: DashColor
        if g.kind == AsukaStage.S {
            tile = evaContour([x, y, x + step * 0.55, y, x + step * 0.95, y + h * 0.48, x + step * 0.54, y + h,
                                     x, y + h, x + step * 0.39, y + h * 0.48])
            color = i < 9 ? g.primary : (i < 15 ? g.secondary : g.danger)
        } else if g.kind == AsukaStage.X1 {
            let top = y - (i >= 14 ? h * (0.16 + 0.12 * toDouble(i - 14)) : 0.0)
            tile = evaContour([x, y + h, x + step * 0.45, top, x + step * 0.97, top, x + step * 0.54, y + h])
            color = i >= 14 ? g.secondary : (i >= 10 ? g.danger : g.primary)
        } else if g.kind == AsukaStage.X2 {
            let tooth = h * (0.60 + 0.19 * toDouble((i * 5) % 4))
            tile = evaContour([x, y + h, x + step * 0.54, y + h - tooth, x + step * 0.98, y + h - tooth,
                                     x + step * 0.66, y + h * 0.74, x + step * 0.43, y + h * 0.67, x + step * 0.37, y + h])
            color = i < 9 ? g.primary : (i < 15 ? g.danger : g.secondary)
        } else {
            tile = evaContour([x + step * 0.26, y, x + step * 0.94, y, x + step * 0.68, y + h, x, y + h])
            color = evaSignalColor(g, frac)
        }
        let idle = g.kind == AsukaStage.D ? withAlpha(g.primary, 0.16 * alpha) : withAlpha(color, 0.18 * alpha)
        c.fillPath(path: tile, color: lit ? withAlpha(color, 0.96 * alpha) : idle)
    }
}

private func evaOpticalArc(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ x: Double, _ y: Double, _ r: Double) {
    let m = f.ctx.metrics
    let line = mLine(m, 1.55)
    for rail in 0..<2 {
        c.drawArc(cx: x, cy: y, radius: r * (rail == 0 ? 1.0 : 0.925), startDeg: 138.0, endDeg: 222.0,
                  color: withAlpha(g.primary, rail == 0 ? 0.88 : 0.48), lineWidth: line, cap: DashLineCap.butt)
    }
    let ticks = DashPath()
    for i in 0...24 {
        let angle = (138.0 + 84.0 * toDouble(i) / 24.0) * DASH_PI / 180.0
        let inner = r * (i % 6 == 0 ? 0.87 : 0.925)
        ticks.moveTo(x + r * dCos(angle), y + r * dSin(angle))
        ticks.lineTo(x + inner * dCos(angle), y + inner * dSin(angle))
    }
    c.strokePath(path: ticks, color: withAlpha(g.primary, 0.72), lineWidth: line)
    let a = (180.0 + 42.0 * (f.ctx.fx.loadOutFrac - f.ctx.fx.loadRegenFrac)) * DASH_PI / 180.0
    let size = dMax(line * 2.5, r * 0.044)
    c.fillPath(path: evaDiamond(x + r * dCos(a), y + r * dSin(a), size, size), color: g.secondary)
}

private func evaFluidColumn(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect) {
    let m = f.ctx.metrics
    let line = mLine(m, 1.6)
    let tube = box.insetBy(dx: box.width * 0.23, dy: box.height * 0.085)
    c.fillRect(rect: tube, color: withAlpha(g.primary, 0.10))
    c.strokePath(path: evaFramePath(tube), color: withAlpha(g.primary, 0.82), lineWidth: line)
    let inside = tube.insetBy(dx: line * 1.4, dy: line)
    for half in 0..<2 {
        let regen = half == 1
        let ink = regen ? evaGreen : g.primary
        let h = inside.height * 0.5 * (regen ? f.ctx.fx.loadRegenFrac : f.ctx.fx.loadOutFrac)
        if h > 0.0 {
            let liquid = DashRect(x: inside.x, y: regen ? inside.midY : inside.midY - h, width: inside.width, height: h)
            let meniscus = regen ? liquid.maxY : liquid.minY
            c.fillLinearGradient(rect: liquid, x1: liquid.x, y1: inside.midY, x2: liquid.x, y2: meniscus,
                                 colors: [withAlpha(ink, 0.47), ink, g.coreWhite], locations: [0.0, 0.90, 1.0])
            c.save()
            c.clipRect(rect: liquid)
            for i in 0..<3 {
                let u = dRem(f.ctx.now * 0.43 + toDouble(i) * 0.38, 1.0)
                let bubbleY = regen ? liquid.y + h * u : liquid.maxY - h * u
                c.fillCircle(cx: liquid.x + liquid.width * (0.27 + 0.22 * toDouble(i)), cy: bubbleY,
                             radius: dMax(0.8, liquid.width * 0.09), color: withAlpha(g.coreWhite, 0.84))
            }
            c.restore()
        }
        let capY = regen ? tube.maxY : tube.minY
        c.fillRect(rect: DashRect(x: box.x + line, y: capY - line, width: box.width - 2.0 * line, height: 2.0 * line), color: ink)
    }
    let scale = DashPath()
    for i in 1..<10 {
        let y = tube.y + tube.height * toDouble(i) / 10.0
        scale.moveTo(i == 5 ? box.x : tube.maxX, y)
        scale.lineTo(i == 5 ? box.maxX : tube.maxX + box.width * 0.14, y)
    }
    c.strokePath(path: scale, color: withAlpha(g.secondary, 0.87), lineWidth: line)
    let pt = dMin(mSp(m, 10.0), box.height * 0.13)
    evaLabel(c, "OUT", box.midX, tube.minY - pt * 0.85, pt, g.primary, DashTextAlign.center)
    evaLabel(c, "RGN", box.midX, tube.maxY + pt * 0.85, pt, evaGreen, DashTextAlign.center)
}

private func evaPowerLadder(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect) {
    let fx = f.ctx.fx
    let regen = fx.loadRegenFrac > fx.loadOutFrac
    let load = dMax(fx.loadOutFrac, fx.loadRegenFrac)
    let jet = g.kind == AsukaStage.S
    let wing = g.kind == AsukaStage.X1
    let steps = jet ? 14 : 17
    let pitch = box.height / toDouble(steps)
    let width = box.width
    let ridge = DashPath()
    for i in 0..<steps {
        let u = toDouble(i) / toDouble(steps - 1)
        let y = box.maxY - (toDouble(i) + 1.0) * pitch
        let color = regen ? evaGreen : (u < 0.64 ? g.primary : (wing ? g.secondary : (jet ? g.secondary : g.danger)))
        let lit = (regen ? steps - 1 - i : i) < roundInt(load * toDouble(steps))
        let ink = withAlpha(color, lit ? 0.98 : 0.26)
        if jet {
            let w = width * (i % 3 == 0 ? 0.67 : 0.42)
            c.fillRect(rect: DashRect(x: box.x, y: y + pitch * 0.18, width: w, height: pitch * 0.52), color: ink)
        } else if wing {
            let x = box.x + width * (0.12 + 0.41 * dAbs(2.0 * u - 1.0))
            let band = evaContour([x, y + pitch * 0.75, x + width * 0.09, y, x + width * 0.60, y, x + width * 0.48, y + pitch * 0.75])
            c.fillPath(path: band, color: ink)
            if i == 0 {
                ridge.moveTo(x - width * 0.12, y)
            } else {
                ridge.lineTo(x - width * 0.12, y)
            }
        } else {
            let x = box.x + width * (0.04 + 0.09 * toDouble((i * 5) % 4))
            let reach = width * (0.60 + 0.13 * toDouble((i * 7) % 3))
            let slash = evaContour([x, y + pitch * 0.86, x + reach * 0.18, y + pitch * 0.26, x + reach, y - pitch * 0.22,
                                        x + reach * 0.71, y + pitch * 0.47, x + reach * 0.32, y + pitch * 0.69])
            c.fillPath(path: slash, color: ink)
        }
    }
    if jet {
        let y = box.maxY - (regen ? 1.0 - load : load) * (box.height - pitch) - pitch * 0.5
        let x = box.x + width * 0.70
        c.fillPath(path: evaContour([x, y - pitch * 0.48, x + width * 0.24, y, x, y + pitch * 0.48]), color: regen ? evaGreen : g.secondary)
    } else if wing {
        c.strokePath(path: ridge, color: withAlpha(g.secondary, 0.84), lineWidth: mLine(f.ctx.metrics, 1.6))
    }
}

private func evaJetBrackets(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ left: Double, _ right: Double,
                                  _ top: Double, _ bottom: Double) {
    let inset = dMin((bottom - top) * 0.11, mPx(f.ctx.metrics, 9.0))
    let brackets = evaContour([left + inset, top, left, top + inset, left, bottom - inset, left + inset, bottom], false)
    brackets.addPath(evaContour([right - inset, top, right, top + inset, right, bottom - inset, right - inset, bottom], false))
    c.strokePath(path: brackets, color: withAlpha(g.primary, 0.89), lineWidth: mLine(f.ctx.metrics, 2.2))
    let ticks = DashPath()
    for i in 1..<6 {
        let y = top + (bottom - top) * toDouble(i) / 6.0
        ticks.moveTo(right - inset * 0.52, y)
        ticks.lineTo(right, y)
    }
    c.strokePath(path: ticks, color: g.secondary, lineWidth: mLine(f.ctx.metrics, 1.5))
}

private func evaHeader(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ sync: Double) {
    let m = f.ctx.metrics
    let alpha = g.kind == AsukaStage.D ? 1.0 - f.mapMix : 1.0 - smoothstep(f.mapMix / 0.32)
    guard alpha > 0.05 else { return }
    let barY = box.y + mHy(m, 10.0)
    let titleY = box.y + mHy(m, 44.0)
    let step = box.width * 0.0535
    let bar = DashRect(x: box.x, y: barY, width: step * 18.0, height: mHy(m, 16.0))
    evaHeaderTrack(c, f, g, bar, sync, alpha)
    let mark = DashRect(x: box.x, y: titleY - mHy(m, 8.0), width: box.width * 0.142, height: mHy(m, 16.0))
    if g.kind == AsukaStage.A {
        c.fillPath(path: evaDiamond(mark.midX, mark.midY, mark.height * 0.23, mark.height * 0.23), color: withAlpha(g.secondary, alpha))
    } else if g.kind == AsukaStage.E {
        let wave = DashPath()
        for i in 0..<2 {
            let y = mark.midY + mark.height * (toDouble(i) - 0.5) * 0.36
            wave.moveTo(mark.x + mark.width * 0.19, y)
            wave.quadTo(mark.midX, y - mark.height * 0.42, mark.midX, y)
            wave.quadTo(mark.midX + mark.width * 0.13, y + mark.height * 0.26, mark.maxX - mark.width * 0.10, y)
        }
        c.strokePath(path: wave, color: withAlpha(g.primary, alpha), lineWidth: mLine(m, 1.9))
    } else {
        evaStripe(c, mark, withAlpha(g.primary, 0.96 * alpha), mWx(m, 9.0), mWx(m, f.ctx.now * 24.0))
    }
    let titleSize = dMin(mSp(m, 19.0), box.width * 0.072)
    // Keep the upright Mincho terminals and open counters legible at instrument size.
    c.save()
    c.translate(dx: box.x + box.width * 0.175, dy: titleY - titleSize * 0.5)
    c.scale(sx: titleSize / 96.0, sy: titleSize / 96.0)
    c.fillPath(path: g.nameplate, color: withAlpha(g.primary, alpha))
    c.restore()
    evaLabel(c, "// \(g.engTag)", box.x + box.width * 0.56, titleY, dMin(mSp(m, 17.5), box.width * 0.064),
                   withAlpha(g.secondary, alpha))
}

private func evaDriveDeck(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ lite: Bool) {
    let m = f.ctx.metrics
    let fx = f.ctx.fx
    let sync = dClamp(g.syncBase * 0.78 + 0.18 * fx.speedFrac + 0.19 * fx.loadOutFrac, 0.0, 1.0)
    if lite {
        let barY = box.y + mHy(m, 18.0)
        c.drawLine(x1: box.x, y1: barY, x2: box.x + box.width * sync, y2: barY, color: g.primary, width: mLine(m, 2.4))
    } else {
        evaHeader(c, f, g, box, sync)
    }
    let scale = dMin(box.width / 270.0, f.deck.height / 370.0)
    let arcR = 152.0 * scale * dLerp(1.0, 0.59, f.mapMix)
    let arcX = box.x + box.width * dLerp(162.0 / 270.0, 0.44, f.mapMix)
    let arcY = box.y + box.height * 0.438
    let cx = box.x + box.width * dLerp(158.0 / 270.0, 0.54, f.mapMix)
    let speed = fmt0(dMax(0.0, f.ctx.s.speedKmh))
    let base = strLen(speed) >= 3 ? 104.0 : 124.0
    let cy = arcY - mHy(m, 16.0) * (1.0 - f.mapMix)
    let wide = strLen(speed) >= 3 ? 0.96 : 1.08
    let gaugeW = box.width * dLerp(0.145, 0.10, f.mapMix)
    let gaugeH = dMin(176.0 * scale * dLerp(1.0, 0.59, f.mapMix), box.height * 0.79)
    let gauge = DashRect(x: box.x + box.width * 0.035, y: arcY - gaugeH * 0.5, width: gaugeW, height: gaugeH)
    let edge = mLine(m, 2.4)
    let bracketL = gauge.maxX + edge
    let bracketR = box.maxX - edge
    var pt = dMin(mSp(m, base), dMin(box.height * 0.64, box.width / (0.72 * toDouble(strLen(speed)))))
    if !lite {
        if g.kind == AsukaStage.A {
            evaOpticalArc(c, f, g, arcX, arcY, arcR)
        } else if g.kind == AsukaStage.D {
            evaLoadArc(c, f, g, arcX, arcY, arcR)
        } else if g.kind == AsukaStage.E {
            evaFluidColumn(c, f, g, gauge)
        } else {
            evaPowerLadder(c, f, g, gauge)
        }
    }
    if g.kind == AsukaStage.S {
        let room = 2.0 * (dMin(cx - bracketL, bracketR - cx) - 3.0 * edge)
        pt = dMin(pt, room / (0.68 * wide * toDouble(strLen(speed))))
    }
    let readY = dMin(box.maxY - mHy(m, 16.0), cy + pt * 0.62)
    if !lite && g.kind == AsukaStage.S {
        let bracketTop = dMax(box.y + edge, cy - pt * 0.52)
        let bracketBottom = dMin(box.maxY - edge, readY + mSp(m, 15.0))
        evaJetBrackets(c, f, g, bracketL, bracketR, bracketTop, bracketBottom)
    }
    c.save()
    c.translate(dx: cx, dy: cy)
    c.scale(sx: wide, sy: 1.0)
    if !lite {
        c.drawText(text: "88", x: 0.0, y: 0.0, size: pt, weight: DashFontWeight.heavy, color: withAlpha(g.primary, 0.08),
                   align: DashTextAlign.center, monoDigits: true)
        if g.kind == AsukaStage.S || g.kind == AsukaStage.X1 || g.kind == AsukaStage.X2 {
            let shift = mPx(m, 3.2)
            c.drawText(text: speed, x: -shift, y: 0.0, size: pt, weight: DashFontWeight.heavy, color: withAlpha(g.danger, 0.62),
                       align: DashTextAlign.center, monoDigits: true)
            c.drawText(text: speed, x: shift, y: 0.0, size: pt, weight: DashFontWeight.heavy, color: withAlpha(g.secondary, 0.55),
                       align: DashTextAlign.center, monoDigits: true)
        }
    }
    c.drawText(text: speed, x: 0.0, y: 0.0, size: pt, weight: DashFontWeight.heavy, color: g.coreWhite,
               align: DashTextAlign.center, monoDigits: true, glowColor: withAlpha(g.primary, 0.78))
    c.restore()
    evaLoadText(c, f, g, cx, readY, lite)
    if !lite && f.mapMix < 0.12 {
        evaAuxiliary(c, f, g, box, sync, 1.0 - f.mapMix / 0.12)
    }
}

private func evaLoadArc(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ x: Double, _ y: Double, _ outer: Double) {
    let fx = f.ctx.fx
    let regen = fx.loadRegenFrac > fx.loadOutFrac
    let lit = roundInt(dMax(fx.loadOutFrac, fx.loadRegenFrac) * 24.0)
    c.drawArc(cx: x, cy: y, radius: outer * 158.0 / 152.0, startDeg: 134.5, endDeg: 225.5,
              color: withAlpha(g.primary, 0.40), lineWidth: mLine(f.ctx.metrics, 1.5), cap: DashLineCap.butt)
    let inner = outer * 129.0 / 152.0
    for i in 0..<24 {
        let a = 2.35 + 1.58 * toDouble(i) / 24.0 + 0.008
        let b = a + 1.58 / 24.0 - 0.016
        let p = DashPath()
        p.moveTo(x + outer * dCos(a), y + outer * dSin(a))
        p.lineTo(x + outer * dCos(b), y + outer * dSin(b))
        p.lineTo(x + inner * dCos(b), y + inner * dSin(b))
        p.lineTo(x + inner * dCos(a), y + inner * dSin(a))
        p.close()
        let color = regen ? evaGreen : evaSignalColor(g, toDouble(i) / 24.0)
        let on = regen ? 23 - i < lit : i < lit
        c.fillPath(path: p, color: on ? withAlpha(color, 0.96) : withAlpha(g.primary, 0.18))
    }
}

private func evaReadoutShade(_ c: DashCanvas, _ x: Double, _ y: Double, _ rx: Double, _ ry: Double) {
    guard rx > 0.0 && ry > 0.0 else { return }
    c.save()
    c.translate(dx: x, dy: y)
    c.scale(sx: rx, sy: ry)
    c.drawRadialGradient(cx: 0.0, cy: 0.0, radius: 1.0,
                         colors: [withAlpha(evaBlack, 0.28), withAlpha(evaBlack, 0.10), withAlpha(evaBlack, 0.0)],
                         locations: [0.0, 0.48, 1.0])
    c.restore()
}

private func evaLoadText(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ center: Double, _ y: Double, _ lite: Bool) {
    let m = f.ctx.metrics
    let mix = f.ctx.fx.powerMix
    let beast = g.kind == AsukaStage.X2
    let watts = f.ctx.s.vehiclePowerWatts ?? f.ctx.fx.lastValidPowerWatts
    let value = mix >= 0.5 ? "\(fmt0(watts))W" : "\(fmtSigned2(f.ctx.s.longitudinalG))G"
    let pt = mSp(m, 23.0)
    let gap = mPx(m, 12.0)
    // Reserve a signed, four-digit wattage even when the current sample is short.
    let tail = pt * 0.68 * toDouble(iMax(6, strLen(value)))
    let safeEnd = f.deck.maxX - mPx(m, g.kind == AsukaStage.S ? 16.0 : 4.0)
    let x = g.kind == AsukaStage.D ? center : dMin(center, safeEnd - gap - tail)
    if !lite && (beast || g.kind == AsukaStage.X1) {
        evaReadoutShade(c, x + mWx(m, 26.0), y, dMin(f.deck.width * 0.54, mWx(m, 139.0)), mHy(m, 26.0))
    }
    evaLabel(c, "km/h", x - gap, y, mSp(m, 21.0), g.coreWhite, DashTextAlign.right)
    if lite {
        return
    }
    let regen = f.ctx.fx.loadRegenFrac > f.ctx.fx.loadOutFrac
    let outputInk = g.kind == AsukaStage.S || g.kind == AsukaStage.X1 ? g.secondary : g.primary
    let accent = regen ? evaGreen : (beast ? rgba(255.0, 203.0, 126.0) : outputInk)
    let r = mPx(m, 7.0)
    if regen {
        c.drawArc(cx: x, cy: y, radius: r, startDeg: -60.0, endDeg: 246.0, color: accent, lineWidth: mLine(m, 2.2), cap: DashLineCap.round)
        c.drawLine(x1: x - r * 0.45, y1: y - r, x2: x - r * 0.85, y2: y - r * 0.48, color: accent, width: mLine(m, 2.1))
    } else {
        let bolt = DashPath()
        bolt.moveTo(x + r * 0.75, y - r * 1.45)
        bolt.lineTo(x - r, y + r * 0.12)
        bolt.lineTo(x - r * 0.06, y + r * 0.12)
        bolt.lineTo(x - r * 0.42, y + r * 1.45)
        bolt.lineTo(x + r, y - r * 0.20)
        bolt.lineTo(x + r * 0.14, y - r * 0.20)
        bolt.close()
        c.fillPath(path: bolt, color: accent)
    }
    evaLabel(c, value, x + gap, y, pt, withAlpha(accent, dAbs(2.0 * mix - 1.0)))
}

private func evaNeuralTrace(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ alpha: Double) {
    let pulse = dRem(f.ctx.now * 0.16, 1.0) * 1.32 - 0.16
    let x = box.x + box.width * pulse
    let y = box.midY
    let w = box.width * 0.13
    let h = box.height * (0.30 + 0.12 * f.ctx.fx.loadOutFrac)
    let trace = evaContour([box.x - w * 3.0, y, x - w, y, x - w * 0.45, y, x - w * 0.15, y - h,
                                 x + w * 0.11, y + h * 0.84, x + w * 0.39, y - h * 0.39, x + w * 0.70, y,
                                 box.maxX + w * 3.0, y], false)
    c.save()
    c.clipRect(rect: box)
    c.strokePath(path: trace, color: withAlpha(g.secondary, 0.92 * alpha), lineWidth: mLine(f.ctx.metrics, 1.7))
    c.fillCircle(cx: x + w * 0.70, cy: y, radius: mPx(f.ctx.metrics, 2.9), color: withAlpha(g.coreWhite, alpha))
    c.restore()
}

private func evaOscilloscope(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ alpha: Double) {
    let jet = g.kind == AsukaStage.S
    let beast = g.kind == AsukaStage.X2
    let m = f.ctx.metrics
    let load = dMax(f.ctx.fx.loadOutFrac, f.ctx.fx.loadRegenFrac)
    if jet {
        let grid = DashPath()
        for i in 1..<6 {
            let x = box.x + toDouble(i) * box.width / 6.0
            grid.moveTo(x, box.y)
            grid.lineTo(x, box.maxY)
        }
        grid.moveTo(box.x, box.midY)
        grid.lineTo(box.maxX, box.midY)
        c.strokePath(path: grid, color: withAlpha(g.primary, 0.30 * alpha), lineWidth: mLine(m, 1.4))
    } else if beast {
        let limits = DashPath()
        for i in 0..<2 {
            let y = box.midY + (i == 0 ? -0.34 : 0.34) * box.height
            limits.moveTo(box.x, y)
            limits.lineTo(box.maxX, y)
        }
        c.strokePath(path: limits, color: withAlpha(g.primary, 0.70 * alpha), lineWidth: mLine(m, 1.5), dash: [mPx(m, 8.0), mPx(m, 4.0)])
    }
    let wave = DashPath()
    let echo = DashPath()
    let phase = f.ctx.now * (beast ? 7.0 : (jet ? 3.0 : 0.91))
    for i in 0...96 {
        let u = toDouble(i) / 96.0
        let x = box.x + box.width * u
        let env = dSin(u * DASH_PI) * box.height
        let tri = 2.0 * dAbs(dRem(26.0 * u + phase, 2.0) - 1.0) - 1.0
        let a = u * DASH_PI * (jet ? 5.0 : 3.1)
        let depth = jet ? 0.42 : 0.23
        let y = box.midY + env * (beast ? (0.40 + 0.12 * load) * tri : depth * dSin(a - phase))
        let y2 = box.midY + env * (beast ? -0.34 * tri : depth * 0.88 * dSin(a - phase + (jet ? 0.75 : 1.9)))
        if i == 0 {
            wave.moveTo(x, y)
            echo.moveTo(x, y2)
        } else {
            wave.lineTo(x, y)
            echo.lineTo(x, y2)
        }
    }
    c.strokePath(path: echo, color: withAlpha(beast ? g.primary : g.secondary, alpha * 0.90), lineWidth: mLine(m, 1.9))
    c.strokePath(path: wave, color: withAlpha(beast ? g.secondary : g.primary, alpha), lineWidth: mLine(m, beast ? 2.5 : 2.2))
}

private func evaAuxiliary(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ sync: Double, _ alpha: Double) {
    if g.kind == AsukaStage.D {
        evaSpectrum(c, f, g, box, sync, alpha)
        return
    }
    let x = box.x + box.width * 0.025
    let w = box.width * 0.93
    let area = DashRect(x: x, y: box.y + box.height * 0.716, width: w, height: box.height * 0.166)
    let percent = fmt1(sync * 100.0)
    let caption: String
    if g.kind == AsukaStage.X1 {
        let load = dMax(f.ctx.fx.loadOutFrac, f.ctx.fx.loadRegenFrac)
        let pitch = area.width / 18.0
        for i in 0..<18 {
            let wave = 0.5 + 0.5 * dSin(f.ctx.now * 6.5 + toDouble(i) * 0.72)
            let h = area.height * (0.22 + 0.65 * wave) * (0.65 + 0.35 * load)
            let start = area.x + toDouble(i) * pitch
            let top = start + h * 0.24
            let spike = evaContour([start, area.maxY, top, area.maxY - h, top + pitch * 0.47, area.maxY - h * 0.91, start + pitch * 0.68, area.maxY])
            c.fillPath(path: spike, color: withAlpha(i % 4 == 0 || wave > 0.85 ? g.secondary : g.primary, 0.96 * alpha))
        }
        caption = "SYNC \(percent)% // AWAKENING"
    } else if g.kind == AsukaStage.A {
        evaNeuralTrace(c, f, g, area, alpha)
        caption = "SYNC \(percent)% // SILENT STANDBY"
    } else {
        evaOscilloscope(c, f, g, area, alpha)
        if g.kind == AsukaStage.E {
            caption = f.ctx.fx.loadRegenFrac > 0.05 ? "LCL // REGEN FLOW" : "LCL // ECO FLOW"
        } else if g.kind == AsukaStage.S {
            caption = "A10 HARMONIC SYNC \(percent)%"
        } else {
            caption = "LIMITER OFF // BEAST OVERDRIVE"
        }
    }
    let ink = g.kind == AsukaStage.X1 || g.kind == AsukaStage.X2 ? g.secondary : g.primary
    evaLabel(c, caption, area.midX, box.y + box.height * 0.935, mSp(f.ctx.metrics, 12.5), withAlpha(ink, 0.90 * alpha), DashTextAlign.center)
}

private func evaBatteryTrack(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ pct: Int) {
    let frac = dClamp(toDouble(pct) / 100.0, 0.0, 1.0)
    if g.kind == AsukaStage.A || g.kind == AsukaStage.E {
        let eco = g.kind == AsukaStage.E
        let glass = eco ? box : box.insetBy(dx: 0.0, dy: box.height * 0.12)
        evaReservoir(c, f.ctx.metrics, glass, frac, g.primary, eco ? evaGreen : g.secondary, eco ? 5 : 8, eco ? 0.0 : glass.height * 0.16, 1.0, eco ? 0.86 : 0.48)
        return
    }
    let count = g.kind == AsukaStage.S ? 12 : (g.kind == AsukaStage.X1 ? 14 : 10)
    let cut = g.kind == AsukaStage.X1 ? 0.0 : (g.kind == AsukaStage.S ? box.height : dMin(box.height, box.width / toDouble(count) * 0.46))
    let step = (box.width - cut) / toDouble(count)
    for i in 0..<count {
        let x = box.x + step * toDouble(i)
        let tile: DashPath
        let color: DashColor
        if g.kind == AsukaStage.X1 {
            tile = evaDiamond(x + step * 0.50, box.midY, step * 0.46, dMin(step * 0.46, box.height * 0.50))
            color = i < 3 ? g.danger : (i < 9 ? g.primary : g.secondary)
        } else {
            let width = step * 0.78
            tile = evaContour([x, box.maxY, x + cut, box.y, x + width + cut, box.y, x + width, box.maxY])
            if g.kind == AsukaStage.X2 {
                color = i < 5 ? g.primary : (i < 8 ? g.danger : g.secondary)
            } else {
                color = i < 3 ? g.danger : (i < count - 3 ? g.primary : g.secondary)
            }
        }
        c.fillPath(path: tile, color: withAlpha(color, i < roundInt(frac * toDouble(count)) ? 0.96 : 0.20))
    }
}

private func evaScope(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ alpha: Double) {
    let phase = f.ctx.now * 6.5
    let wave = DashPath()
    let echo = DashPath()
    for i in 0...80 {
        let u = toDouble(i) / 80.0
        let env = dSin(u * DASH_PI) * box.height * 0.48
        let x = box.x + u * box.width
        let y = box.midY + env * dSin(u * DASH_PI * 6.0 - phase)
        let y2 = box.midY + env * 0.72 * dCos(u * DASH_PI * 6.0 * 0.76 + phase * 0.8)
        if i == 0 {
            wave.moveTo(x, y)
            echo.moveTo(x, y2)
        } else {
            wave.lineTo(x, y)
            echo.lineTo(x, y2)
        }
    }
    c.drawLine(x1: box.minX, y1: box.midY, x2: box.maxX, y2: box.midY, color: withAlpha(g.primary, 0.24 * alpha), width: mLine(f.ctx.metrics, 1.4))
    c.strokePath(path: echo, color: withAlpha(g.danger, 0.28 * alpha), lineWidth: mLine(f.ctx.metrics, 4.4))
    c.strokePath(path: echo, color: withAlpha(g.danger, 0.90 * alpha), lineWidth: mLine(f.ctx.metrics, 2.0))
    c.strokePath(path: wave, color: withAlpha(g.secondary, 0.28 * alpha), lineWidth: mLine(f.ctx.metrics, 4.6))
    c.strokePath(path: wave, color: withAlpha(g.secondary, alpha), lineWidth: mLine(f.ctx.metrics, 2.2))
}

private func evaSpectrum(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ box: DashRect, _ sync: Double, _ alpha: Double) {
    let x = box.x + box.width * 0.02
    let w = box.width * 0.94
    let h = box.height
    let load = dMax(f.ctx.fx.loadOutFrac, f.ctx.fx.loadRegenFrac)
    let intensity = 0.50 + 0.24 * f.ctx.fx.speedFrac + 0.26 * load
    for i in 0..<18 {
        let wave = 0.5 + 0.5 * dSin(f.ctx.now * 6.5 + toDouble(i) * 0.72)
        let height = h * 0.098 * (0.24 + 0.76 * wave) * intensity
        let p = DashRect(x: x + toDouble(i) * w / 18.0, y: box.y + h * 0.785 - height, width: w / 18.0 * 0.76, height: height)
        let color = wave > 0.62 ? g.danger : (i % 4 == 0 ? g.secondary : g.primary)
        c.fillRect(rect: p, color: withAlpha(color, 0.95 * alpha))
    }
    evaScope(c, f, g, DashRect(x: x, y: box.y + h * 0.804, width: w, height: h * 0.094), alpha)
    evaLabel(c, "SYNC \(fmt1(sync * 100.0))% // PLUG ACTIVE", x + w * 0.5, box.y + h * 0.935, mSp(f.ctx.metrics, 12.5),
                   withAlpha(g.primary, 0.88 * alpha), DashTextAlign.center)
}

// Match the factory TPMS pressure and thermal thresholds used by the shared tire widget.
private func evaTireLevel(_ pressure: Double?, _ temp: Double?) -> Int {
    let p = pressure ?? 2.4
    let heat = temp ?? 25.0
    if p < 1.55 || p > 3.35 || heat >= 62.0 {
        return 2
    }
    if p < 1.85 || p > 3.10 || heat >= 52.0 {
        return 1
    }
    return 0
}

private func evaPocket(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette) {
    let ctx = f.ctx
    let m = ctx.metrics
    let box = f.pocket
    let nav = ctx.effectiveNav
    if g.kind == AsukaStage.X1 || g.kind == AsukaStage.X2 {
        if ctx.signals.isNavActive || ctx.signals.hasVehicleBattery || ctx.battery.voltageText != nil {
            evaReadoutShade(c, box.midX, box.midY, box.width * 0.73, box.height * 0.77)
        }
    }
    if (m.isCompactScreen || nav.simpleMode) && ctx.signals.isNavActive {
        let scale = dMin(box.width * 0.17, box.height * 0.30)
        drawNavTurnGlyph(canvas: c, cx: box.x + scale, cy: box.midY, scale: scale / 11.0, maneuver: nav.maneuver, color: g.secondary)
        let distance = nav.maneuver == NavigationManeuver.arrive ? nav.remainingDistanceMeters : nav.nextTurnDistanceMeters
        if distance > 0.0 {
            let value = distance >= 1000.0 ? "\(fmt1(distance / 1000.0)) km" : "\(fmt0(distance)) m"
            evaLabel(c, value, box.maxX, box.midY, dMin(mSp(m, 34.0), box.width * 0.17), g.coreWhite, DashTextAlign.right)
        }
        if let voltage = ctx.battery.voltageText {
            evaLabel(c, voltage, box.maxX, box.y + box.height * 0.85, mSp(m, 18.0), g.primary, DashTextAlign.right)
        }
        return
    }
    guard ctx.signals.hasVehicleBattery || ctx.battery.voltageText != nil else { return }
    let x = box.maxX
    let h = box.height
    evaLabel(c, g.powerBadge, x, box.y + h * 0.065, dMin(mSp(m, 15.0), box.width * 0.078), g.primary, DashTextAlign.right)
    let hasPct = ctx.battery.percent != nil
    let main = hasPct ? ctx.battery.percentText : (ctx.battery.voltageText ?? "")
    let pt = dMin(dMin(mSp(m, 72.0), h * 0.58), box.width / (0.64 * toDouble(iMax(1, strLen(main)))))
    c.save()
    c.translate(dx: x, dy: box.y + h * 0.41)
    c.scale(sx: 0.90, sy: 1.04)
    c.drawText(text: main, x: 0.0, y: 0.0, size: pt, weight: DashFontWeight.heavy, color: g.coreWhite,
               align: DashTextAlign.right, monoDigits: true, glowColor: withAlpha(g.primary, 0.80))
    c.restore()
    let detailY = box.y + h * 0.74
    let detailPt = dMin(mSp(m, 21.5), box.width * 0.114)
    var rangeEnd = x
    if hasPct {
        if let voltage = ctx.battery.voltageText {
            evaLabel(c, voltage, x, detailY, detailPt, g.secondary, DashTextAlign.right)
            rangeEnd -= detailPt * (0.65 * toDouble(strLen(voltage)) + 0.5)
        }
    }
    if let km = ctx.s.vehicleRangeKm {
        if km >= 0.0 {
            evaLabel(c, "\(fmt0(km)) km", rangeEnd, detailY, detailPt, g.primary, DashTextAlign.right)
        }
    }
    if let pct = ctx.battery.percent {
        if g.kind != AsukaStage.D {
            let track = DashRect(x: box.x + box.width * 0.03, y: box.y + h * 0.885, width: box.width * 0.97, height: h * 0.105)
            evaBatteryTrack(c, f, g, track, pct)
            return
        }
        let step = box.width * 0.0485
        let start = x - 20.0 * step
        for i in 0..<20 {
            let color = i < 4 ? g.danger : (i < 13 ? g.primary : g.secondary)
            c.fillRect(rect: DashRect(x: start + step * toDouble(i), y: box.y + h * 0.885, width: step * 0.76, height: h * 0.105),
                       color: i < roundInt(toDouble(pct) / 5.0) ? withAlpha(color, 0.96) : withAlpha(g.primary, 0.16))
        }
    }
}

// Reserve only the actual wheel fields. Single-wheel and temperature-only packets keep their own identity.
private func evaWheel(_ c: DashCanvas, _ m: DashScaleMetrics, _ label: String, _ p: Double?, _ temp: Double?,
                            _ x: Double, _ y: Double, _ stacked: Bool, _ g: AsukaStagePalette) -> Double {
    guard p != nil || temp != nil else { return x }
    let level = evaTireLevel(p, temp)
    let color = level == 2 ? evaRed : (level == 1 ? evaAmber : evaGreen)
    let pt = dClamp(mSp(m, 18.0), 16.5, 18.5)
    let py = stacked && temp != nil ? y - mHy(m, 8.0) : y
    c.fillCircle(cx: x + mPx(m, 3.5), cy: py, radius: mPx(m, 3.5), color: color)
    let tagX = x + mWx(m, 11.0)
    evaLabel(c, label, tagX, py, mSp(m, 16.5), g.primary)
    var end = tagX + mSp(m, 13.5)
    if let pressure = p {
        evaLabel(c, fmt1(pressure), end, py, pt, level > 0 ? color : g.coreWhite)
        end += pt * 1.74
    }
    if let degrees = temp {
        let txt = "\(fmt0(degrees))°C"
        let size = mSp(m, 16.5)
        let tx = stacked ? tagX : end + mWx(m, 4.0)
        evaLabel(c, txt, tx, stacked ? y + mHy(m, 14.0) : y, size, level > 0 ? color : withAlpha(g.coreWhite, 0.78))
        end = dMax(end, tx + toDouble(strLen(txt)) * size * 0.62)
    }
    return end + mWx(m, 12.0)
}

// Fixed 24-unit artwork, shared by all six stages at their native footer size.
private func evaWeatherPath(_ kind: String) -> DashPath {
    let p = DashPath()
    if kind == "晴" {
        p.addRoundedRect(DashRect(x: -4.3, y: -4.3, width: 8.6, height: 8.6), 4.3)
        for i in 0..<8 {
            let a = toDouble(i) * DASH_PI / 4.0
            p.moveTo(7.4 * dCos(a), 7.4 * dSin(a))
            p.lineTo(10.0 * dCos(a), 10.0 * dSin(a))
        }
    } else if kind == "风" {
        p.moveTo(-9.5, -2.0)
        p.lineTo(2.0, -2.0)
        p.quadTo(11.0, -2.0, 7.0, -7.0)
        p.quadTo(4.0, -10.0, 2.0, -6.4)
        p.moveTo(-7.0, 2.5)
        p.lineTo(4.0, 2.5)
        p.quadTo(11.0, 2.5, 7.0, 7.0)
        p.quadTo(5.0, 9.0, 3.0, 7.0)
    } else if kind == "气温" {
        p.moveTo(-2.5, 1.5)
        p.lineTo(-2.5, -6.5)
        p.quadTo(-2.5, -11.0, 1.2, -9.0)
        p.quadTo(2.5, -8.2, 2.5, -6.5)
        p.lineTo(2.5, 1.5)
        p.quadTo(8.0, 9.5, 0.0, 9.5)
        p.quadTo(-8.0, 9.5, -2.5, 1.5)
        p.close()
        p.moveTo(0.0, -2.0)
        p.lineTo(0.0, 5.5)
    } else {
        let base = (kind == "阴" || kind == "多云") ? 5.5 : 1.5
        p.moveTo(-5.8, base)
        p.quadTo(-12.0, base - 0.2, -9.0, base - 5.0)
        p.quadTo(-7.8, base - 7.0, -5.2, base - 6.2)
        p.quadTo(-2.5, base - 13.8, 3.0, base - 10.0)
        p.quadTo(5.0, base - 8.6, 5.1, base - 6.3)
        p.quadTo(10.0, base - 6.5, 10.0, base - 2.8)
        p.quadTo(9.8, base, 6.1, base)
        p.close()
        if kind == "多云" {
            p.moveTo(2.8, -6.7)
            p.quadTo(8.0, -12.2, 10.0, -5.4)
        } else if kind == "雷" {
            p.moveTo(1.7, 3.2)
            p.lineTo(-2.5, 6.8)
            p.lineTo(1.1, 6.8)
            p.lineTo(-1.8, 10.2)
        } else if kind == "雪" {
            for i in 0..<3 {
                let a = DASH_PI * (0.5 + toDouble(i) / 3.0)
                p.moveTo(-3.4 * dCos(a), 7.0 - 3.4 * dSin(a))
                p.lineTo(3.4 * dCos(a), 7.0 + 3.4 * dSin(a))
            }
        } else if kind == "雨" {
            for i in 0..<3 {
                let x = -4.5 + 5.0 * toDouble(i)
                p.moveTo(x, 4.5)
                p.lineTo(x - 2.0, 8.8)
            }
        } else if kind == "雾" {
            p.moveTo(-7.8, 5.0)
            p.lineTo(5.3, 5.0)
            p.moveTo(-4.7, 9.0)
            p.lineTo(8.3, 9.0)
        }
    }
    return p
}

private struct AsukaWeatherGlyph {
    let terms: [String]
    let path: DashPath
}

// Match compound Amap conditions in precipitation order, e.g. 雷阵雨 and 雨夹雪.
private let evaWeatherGlyphs = [
    AsukaWeatherGlyph(terms: ["雷"], path: evaWeatherPath("雷")),
    AsukaWeatherGlyph(terms: ["雪", "冰雹", "冰粒"], path: evaWeatherPath("雪")),
    AsukaWeatherGlyph(terms: ["雨"], path: evaWeatherPath("雨")),
    AsukaWeatherGlyph(terms: ["雾", "霾", "沙", "尘"], path: evaWeatherPath("雾")),
    AsukaWeatherGlyph(terms: ["多云", "少云", "晴间云"], path: evaWeatherPath("多云")),
    AsukaWeatherGlyph(terms: ["阴", "云"], path: evaWeatherPath("阴")),
    AsukaWeatherGlyph(terms: ["晴"], path: evaWeatherPath("晴")),
    AsukaWeatherGlyph(terms: ["风", "飓", "龙卷"], path: evaWeatherPath("风"))
]
private let evaThermometer = evaWeatherPath("气温")

func evaWeatherIcon(_ condition: String) -> DashPath {
    for glyph in evaWeatherGlyphs {
        for term in glyph.terms {
            if condition.contains(term) {
                return glyph.path
            }
        }
    }
    return evaThermometer
}

private func evaFooter(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette) {
    let ctx = f.ctx
    let m = ctx.metrics
    let panel43 = ctx.screen.id == "4.3inch"
    let work = f.stage.workRect
    let top = f.footerY
    let h = work.maxY - top - mHy(m, 6.5)
    let rect = DashRect(x: work.minX, y: top, width: work.width, height: h)
    c.fillRect(rect: rect, color: panel43 ? evaBlack : rgba(4.0, 5.0, 8.0, 0.90))
    c.drawLine(x1: rect.minX, y1: top, x2: rect.maxX, y2: top, color: withAlpha(g.primary, 0.28), width: mLine(m, 4.8))
    c.drawLine(x1: rect.minX, y1: top, x2: rect.maxX, y2: top, color: g.primary, width: mLine(m, 2.0))
    if g.kind == AsukaStage.X1 || g.kind == AsukaStage.X2 {
        let beast = g.kind == AsukaStage.X2
        let accent = beast ? g.danger : g.secondary
        let track = DashRect(x: rect.minX, y: top - mHy(m, 2.5), width: rect.width, height: mHy(m, 4.0))
        let sweep = dRem(ctx.now * (beast ? 0.43 : 0.31), 1.0)
        let cx = rect.minX + (beast ? 1.0 - sweep : sweep) * rect.width
        let reach = rect.width * 0.16
        c.fillLinearGradient(rect: track, x1: cx - reach, y1: top, x2: cx + reach, y2: top,
                             colors: [withAlpha(accent, 0.0), accent, g.coreWhite, withAlpha(accent, 0.0)], locations: [0.0, 0.47, 0.52, 1.0])
    }
    if g.kind != AsukaStage.A && g.kind != AsukaStage.E {
        let cap = mWx(m, 16.0)
        evaStripe(c, DashRect(x: work.minX, y: top + 2.0, width: cap, height: h - 2.0), withAlpha(g.primary, 0.84), mPx(m, 11.0), mPx(m, ctx.now * 25.0))
        if !panel43 {
            evaStripe(c, DashRect(x: work.maxX - cap, y: top + 2.0, width: cap, height: h - 2.0), withAlpha(g.primary, 0.84), mPx(m, 11.0), -mPx(m, ctx.now * 25.0))
        }
    }
    var left = work.minX + mWx(m, 26.0)
    var right = work.maxX - mWx(m, 26.0)
    if let fk = ctx.screen.floatingKeepout {
        if fk.maxY > top && fk.minY < work.maxY {
            if fk.midX > work.midX {
                right = fk.minX - mWx(m, 9.0)
            } else {
                left = fk.maxX + mWx(m, 9.0)
            }
        }
    }
    let y = top + h * 0.51
    let tight = m.isCompactScreen || (right - left) / m.geomScale < 715.0
    let clockPt = mSp(m, 22.0)
    evaLabel(c, snapshotClockText(ctx.s), left, y, clockPt, g.coreWhite)
    var x = left + clockPt * 2.79 + mWx(m, 10.0)
    let divider = withAlpha(g.primary, 0.55)
    c.drawLine(x1: x, y1: y - mHy(m, 10.0), x2: x, y2: y + mHy(m, 10.0), color: divider, width: mLine(m, 1.5))
    x += mWx(m, 10.0)
    let trip = "\(fmt1(ctx.s.displayedTripDistanceKm)) km"
    let tires = ctx.s.tirePressure
    let showTires = hasPriorityTirePressure(ctx) && tires.hasSamples
    let tripUnits = 0.56 * toDouble(strLen(trip))
    let frontX = 117.0
    let reserveFront = panel43 && showTires && (tires.frontPressureBar != nil || tires.frontTemperatureC != nil)
    let tripPt = reserveFront ? dMin(mSp(m, 19.5), (frontX - x - 5.0) / tripUnits) : mSp(m, 19.5)
    let tagPt = mSp(m, 16.5)
    if tight {
        evaLabel(c, "TRIP", x, y - mHy(m, 12.0), tagPt * 0.85, g.primary)
        evaLabel(c, trip, x, y + mHy(m, 10.0), tripPt, g.coreWhite)
    } else {
        evaLabel(c, "TRIP", x, y, tagPt, g.primary)
        x += tagPt * 2.68
        evaLabel(c, trip, x, y, tripPt, g.coreWhite)
    }
    x += tripPt * tripUnits + mWx(m, 13.0)
    if showTires {
        // The 480×272 panel overlays ABS/lock at x≈165–217, TCS at 272–295
        // and lamps from 379 to the right edge. Keep readings in the gaps.
        if panel43 {
            x = frontX
        } else {
            c.drawLine(x1: x, y1: y - mHy(m, 10.0), x2: x, y2: y + mHy(m, 10.0), color: divider, width: mLine(m, 1.5))
            x += mWx(m, 10.0)
        }
        x = evaWheel(c, m, "F", tires.frontPressureBar, tires.frontTemperatureC, x, y, tight, g)
        x = evaWheel(c, m, "R", tires.rearPressureBar, tires.rearTemperatureC, panel43 ? 224.0 : x, y, tight, g)
    }
    let room = right - x
    guard room > 0.0 else { return }
    let status = panel43 ? (g.compactFooterStatus ?? g.footerStatus) : g.footerStatus
    let statusUnits = 0.63 * toDouble(strLen(status))
    let statusPt = dMin(mSp(m, 16.5), room / statusUnits)
    var statusY = y
    let weather = ctx.s.weather
    if weather.hasData {
        var temperature = ""
        if let degrees = weather.temperatureC {
            temperature = "\(fmt0(degrees))°C"
        }
        let units = temperature.isEmpty ? 1.20 : 1.43 + 0.72 * toDouble(strLen(temperature))
        let weatherPt = dMin(mSp(m, 21.0), h * 0.44)
        let gap = mWx(m, 10.0)
        var start = x + gap
        var weatherY = y
        var size = weatherPt
        if panel43 {
            // Bias weather left, keeping wide negative temperatures clear of TCS.
            size = dMin(weatherPt, 66.0 / units)
            start = dMax(302.0, 332.0 - size * units * 0.5)
        } else if room >= weatherPt * units + statusPt * statusUnits + 2.0 * gap {
            c.drawLine(x1: x, y1: y - mHy(m, 10.0), x2: x, y2: y + mHy(m, 10.0), color: divider, width: mLine(m, 1.5))
        } else {
            size = dMin(weatherPt, room / units)
            start = right - size * units
            weatherY = top + h * 0.32
            statusY = top + h * 0.75
        }
        c.save()
        c.translate(dx: start + size * 0.60, dy: weatherY)
        c.scale(sx: size / 20.0, sy: size / 20.0)
        c.strokePath(path: evaWeatherIcon(weather.conditionText), color: g.coreWhite, lineWidth: 2.1, cap: DashLineCap.round, join: DashLineJoin.round)
        c.restore()
        if !temperature.isEmpty {
            evaLabel(c, temperature, start + size * 1.43, weatherY, size, g.coreWhite)
        }
    }
    let ink = panel43 ? withAlpha(g.secondary, 0.35) : g.secondary
    evaLabel(c, status, right, statusY, statusPt, ink, DashTextAlign.right)
}

private struct EVAShift {
    let frame: EVAFrame
    let old: AsukaStagePalette
    let new: AsukaStagePalette
    let p: Double
    let hud: Double
}

private func evaQuart(_ x: Double) -> Double {
    let u = 1.0 - dClamp(x, 0.0, 1.0)
    return 1.0 - u * u * u * u
}

private func evaCubic(_ x: Double) -> Double {
    let t = dClamp(x, 0.0, 1.0)
    let u = 1.0 - t
    return t < 0.5 ? 4.0 * t * t * t : 1.0 - 4.0 * u * u * u
}

private func renderAsukaGearTransition(_ c: DashCanvas, _ f: EVAFrame, _ old: AsukaStagePalette, _ new: AsukaStagePalette, _ p: Double) {
    var hud = 0.32
    if p < 0.22 {
        let u = 1.0 - p / 0.22
        hud += 0.68 * u * u * u
    } else if p > 0.68 {
        hud += 0.68 * evaCubic((p - 0.68) / 0.32)
    }
    let shift = EVAShift(frame: f, old: old, new: new, p: p, hud: hud)
    evaOctWarpPortal(c, shift)
}

private func evaShiftTitle(_ c: DashCanvas, _ s: EVAShift, _ label: String, _ start: Double, _ end: Double) {
    let a = dClamp(dMin((s.p - start) / 0.16, (end - s.p) / 0.20), 0.0, 1.0)
    guard a > 0.01 else { return }
    let f = s.frame
    let m = f.ctx.metrics
    let x = f.screen.midX
    let y = f.screen.midY
    let glyphSize = mSp(m, 96.0)
    let phase = dClamp((s.p - start) / (end - start), 0.0, 1.0)
    let echoAlpha = 0.68 * a * (1.0 - smoothstep(phase))
    c.save()
    c.clipOutKeepouts()
    c.drawRadialGlow(cx: x, cy: y, radius: mPx(m, 180.0), innerColor: withAlpha(evaBlack, 0.84 * a), outerColor: withAlpha(evaBlack, 0.0))
    evaLabel(c, label, x, y - mHy(m, 62.0), mSp(m, 19.0), withAlpha(s.new.primary, a), DashTextAlign.center)
    if echoAlpha > 0.01 {
        let reach = glyphSize * (strLen(s.new.code) > 1 ? 1.02 : 0.78)
        let offset = reach * phase * (2.0 - phase)
        let strokePercent = 100.0 * mLine(m, 2.4) / glyphSize
        for side in 0..<2 {
            let ink = side == 0 ? s.old.primary : s.new.primary
            c.drawText(text: s.new.code, x: side == 0 ? x - offset : x + offset, y: y, size: glyphSize,
                       weight: DashFontWeight.heavy, color: withAlpha(ink, 0.0), align: DashTextAlign.center, monoDigits: true,
                       strokeColor: withAlpha(ink, echoAlpha), strokeWidthPercent: strokePercent)
        }
    }
    c.drawText(text: s.new.code, x: x, y: y, size: glyphSize, weight: DashFontWeight.heavy,
               color: withAlpha(s.new.coreWhite, a), align: DashTextAlign.center, monoDigits: true, glowColor: withAlpha(s.new.primary, 0.85 * a))
    evaLabel(c, s.new.kanjiTitle, x, y + mHy(m, 62.0), mSp(m, 18.5), withAlpha(s.new.coreWhite, a), DashTextAlign.center)
    c.restore()
}


private func evaOctWarpPortal(_ c: DashCanvas, _ s: EVAShift) {
    let f = s.frame
    let v = evaQuart(s.p / 0.80)
    let r = v * evaDistance(f.screen.width, f.screen.height) * 0.62
    let angle = (1.0 - v) * 1.15 + DASH_PI / 8.0
    let x = f.screen.midX
    let y = f.screen.midY
    evaScene(c, f, s.old, s.hud * 0.45, lite: true)
    if r > 0.0 {
        c.save()
        c.clipPath(path: evaPolygon(x, y, r, 8, angle))
        evaScene(c, f, s.new, s.hud)
        c.restore()
    }
    let fade = dClamp((1.0 - s.p) / 0.28, 0.0, 1.0)
    for k in 0..<5 {
        let ring = evaPolygon(x, y, r * (1.0 - 0.14 * toDouble(k)), 8, angle + 0.12 * toDouble(k))
        let ink = k % 2 == 0 ? s.new.primary : s.new.secondary
        let a = fade * (1.0 - toDouble(k) * 0.16)
        c.strokePath(path: ring, color: withAlpha(ink, 0.30 * a), lineWidth: mLine(f.ctx.metrics, 8.0))
        c.strokePath(path: ring, color: withAlpha(k == 0 ? s.new.coreWhite : ink, a), lineWidth: mLine(f.ctx.metrics, k == 0 ? 4.0 : 2.2))
    }
    evaShiftTitle(c, s, "EVA-01 // AWAKENING", 0.02, asukaX1PortalTitleEnd)
}


// Fixed Mincho outlines give the status plates the same metrics on both platforms.

private func evaNameplateX1() -> DashPath {
    return evaOutlines(0, [
        "1108,12 1124,12 1124,16 1132,16 1132,20 1144,20 1144,24 1152,24 1156,32 1164,32 1164,36 1172,40 1172,48 1176,48 1176,64 1172,64 1172,72 1168,72 1160,84 1192,84 1192,80 1196,80 1196,72 1200,72 1200,64 1204,64 1204,56 1208,56 1208,48 1212,48 1212,40 1216,40 1220,16 1224,16 1224,12 1232,12 1232,16 1260,20 1260,24 1272,24 1272,28 1288,32 1288,44 1284,44 1284,48 1268,48 1268,52 1260,52 1260,56 1256,56 1256,60 1252,60 1244,72 1236,72 1236,76 1232,76 1232,80 1224,80 1224,84 1264,84 1264,80 1268,80 1268,76 1272,76 1272,72 1276,72 1276,68 1288,60 1288,64 1296,64 1304,76 1312,76 1312,80 1316,80 1324,92 1332,92 1332,100 1336,100 1336,112 1328,112 1328,116 1300,116 1300,120 1292,120 1288,128 1272,132 1272,136 1260,144 1260,152 1256,152 1256,212 1260,212 1260,276 1256,276 1256,284 1248,284 1248,288 1212,288 1212,284 1208,284 1208,328 1272,328 1272,324 1280,324 1280,316 1284,316 1284,308 1288,308 1288,296 1292,296 1292,284 1296,284 1300,260 1304,260 1304,256 1316,256 1316,308 1312,308 1312,320 1316,320 1316,324 1324,324 1324,328 1328,328 1328,336 1332,336 1332,348 1328,348 1328,356 1324,356 1316,368 1300,368 1300,372 1180,372 1180,368 1168,368 1168,364 1160,360 1160,272 1132,272 1132,276 1148,276 1148,280 1152,280 1152,292 1148,292 1148,296 1136,296 1136,300 1132,300 1132,308 1128,308 1128,316 1120,320 1120,328 1116,328 1108,340 1100,340 1096,348 1088,348 1084,356 1076,356 1076,360 1068,360 1068,364 1056,364 1056,368 1044,368 1044,372 1028,372 1028,376 1000,376 1000,380 972,380 972,376 968,376 968,368 976,368 976,364 988,364 988,360 1000,360 1000,356 1012,356 1012,352 1020,352 1020,348 1036,344 1040,336 1048,336 1048,332 1052,332 1052,328 1056,328 1056,324 1060,324 1060,320 1064,320 1064,316 1076,308 1076,300 1080,300 1080,292 1084,292 1084,288 1044,288 1044,284 1040,284 1040,104 1048,104 1048,108 1060,108 1060,112 1068,112 1068,116 1076,116 1076,120 1088,120 1088,124 1208,124 1208,120 1212,120 1212,116 1216,116 1224,104 1240,108 1240,112 1244,112 1244,116 1252,116 1252,120 1256,120 1256,112 1260,112 1260,100 1032,100 1028,136 1024,136 1024,148 1020,148 1020,156 1016,156 1012,164 1004,164 1004,168 984,168 984,164 976,160 976,152 972,152 972,124 976,124 976,116 992,112 992,108 996,108 996,104 1008,96 1008,88 1012,88 1012,68 1016,68 1016,64 1028,64 1028,80 1032,80 1032,84 1056,84 1056,76 1052,76 1052,64 1048,64 1048,56 1044,56 1040,40 1028,32 1024,16 1044,16 1044,20 1068,24 1068,28 1084,32 1084,36 1096,44 1096,56 1100,56 1100,64 1096,64 1096,72 1092,72 1092,80 1088,80 1088,84 1136,84 1136,80 1132,80 1132,72 1128,72 1124,48 1120,48 1116,32 1112,32 1112,28 1108,28 1108,20 1104,20",
        "1584,8 1588,8 1588,12 1596,12 1596,16 1600,16 1600,20 1604,20 1604,24 1608,24 1616,36 1624,36 1624,12 1632,12 1632,16 1640,16 1640,20 1648,20 1648,24 1656,24 1656,28 1664,28 1664,32 1672,32 1672,36 1744,36 1744,32 1748,32 1748,28 1752,28 1752,24 1756,24 1756,20 1768,12 1768,16 1776,16 1784,28 1792,28 1792,32 1804,40 1804,52 1800,52 1800,56 1792,56 1792,164 1788,164 1784,172 1748,172 1748,168 1744,168 1744,156 1672,156 1672,168 1664,168 1664,172 1644,172 1644,176 1652,176 1652,180 1668,180 1668,184 1684,188 1684,164 1688,164 1688,160 1692,160 1692,164 1728,164 1728,168 1740,168 1740,172 1744,172 1744,184 1740,184 1740,188 1732,188 1732,220 1748,220 1748,212 1752,212 1752,208 1756,208 1756,204 1760,204 1760,200 1772,192 1772,196 1780,196 1780,200 1784,200 1784,204 1788,204 1788,208 1792,208 1792,212 1796,212 1796,216 1808,224 1808,236 1732,236 1732,280 1740,280 1740,276 1744,276 1744,272 1748,272 1748,268 1752,268 1752,264 1756,264 1756,260 1768,252 1768,256 1776,256 1776,260 1780,260 1780,264 1784,264 1784,268 1788,268 1788,272 1792,272 1792,276 1804,284 1804,292 1800,292 1800,296 1732,296 1732,348 1752,348 1752,340 1756,340 1756,336 1760,336 1760,332 1764,332 1772,320 1780,320 1788,332 1796,332 1796,336 1800,336 1800,340 1804,340 1804,344 1816,352 1816,364 1620,364 1620,368 1612,364 1612,368 1608,368 1608,372 1600,372 1600,376 1576,376 1576,372 1568,368 1568,344 1500,344 1500,364 1496,364 1496,372 1492,372 1492,376 1476,376 1476,380 1468,380 1468,376 1460,376 1460,372 1456,372 1456,84 1468,84 1468,88 1476,88 1476,92 1484,92 1488,100 1496,100 1496,104 1500,104 1500,52 1452,52 1452,56 1448,56 1448,52 1444,52 1444,32 1456,32 1456,36 1560,36 1560,32 1564,32 1564,28 1568,28 1568,24 1572,24 1572,20 1576,20",
        "76,12 132,16 132,20 140,24 140,32 136,32 132,40 124,40 124,88 132,88 132,84 136,84 136,76 140,76 144,68 156,68 156,72 164,72 164,76 168,76 168,80 172,80 172,84 176,84 176,88 180,88 180,92 192,100 192,108 188,108 188,112 176,112 176,116 168,116 168,124 160,128 160,136 152,140 152,148 144,152 144,160 140,160 140,164 132,168 132,176 124,180 124,192 140,196 140,192 148,188 148,180 152,180 152,172 156,172 156,164 160,164 160,156 164,156 164,148 168,148 172,140 176,140 176,144 188,144 188,148 196,148 196,152 204,152 204,156 212,156 212,160 220,164 220,172 216,172 216,176 204,176 204,180 188,184 180,196 172,196 168,204 160,204 164,212 180,216 180,220 188,224 188,232 192,232 192,252 188,252 188,260 184,260 184,268 180,268 180,272 172,272 172,276 160,276 160,272 152,268 148,252 144,252 144,240 140,240 140,232 136,232 136,228 132,228 132,220 124,216 124,336 128,336 128,364 124,364 124,372 120,372 120,376 100,376 100,380 76,376 76,232 72,232 72,236 64,236 56,248 48,248 44,256 36,256 36,260 28,260 28,264 20,264 20,260 16,260 16,256 20,256 20,248 24,248 24,244 28,244 28,240 32,240 32,236 36,236 36,232 48,224 48,216 60,208 60,200 68,196 68,188 76,184 76,176 80,176 80,172 84,172 84,164 92,160 92,152 96,152 96,144 100,144 100,136 104,136 104,128 108,128 108,120 112,120 112,112 116,112 116,104 40,104 40,108 32,108 32,104 28,104 28,92 24,92 28,84 40,84 40,88 76,88",
        "344,32 352,32 356,40 364,40 372,52 380,52 380,56 388,60 388,76 384,76 384,80 376,80 372,228 368,228 364,300 360,300 360,320 356,320 356,332 352,332 348,348 344,348 336,360 320,364 320,368 304,368 304,372 280,372 280,368 276,368 276,356 272,356 272,348 268,348 264,340 256,340 256,336 244,336 244,332 232,332 232,328 220,328 220,316 300,320 300,316 304,316 304,308 308,308 308,288 312,288 312,260 316,260 316,216 320,216 324,72 284,72 284,108 280,108 280,148 276,148 276,172 272,172 272,192 268,192 268,208 264,208 264,220 260,220 260,232 256,232 252,256 248,256 248,264 244,264 240,280 232,284 232,292 224,296 224,304 220,304 220,308 216,308 216,312 204,320 204,328 200,328 200,332 192,332 192,336 188,336 188,340 184,340 184,344 180,344 172,356 164,356 164,360 160,360 160,364 152,364 148,372 132,376 132,372 128,372 128,364 132,364 132,360 136,360 136,356 140,356 140,352 144,352 144,348 156,340 156,332 168,324 168,316 176,312 176,304 180,304 180,296 184,296 184,288 188,288 188,280 192,280 192,272 196,272 196,264 200,264 200,252 204,252 204,240 208,240 208,228 212,228 212,216 216,216 216,200 220,200 220,176 224,176 224,152 228,152 228,100 232,100 232,72 188,72 188,76 176,76 176,64 172,64 172,56 176,56 176,52 184,52 184,56 324,56 324,52 328,52 328,48 332,48 332,44 336,44",
        "816,132 820,132 820,136 828,136 836,148 844,148 844,152 848,152 848,156 852,156 852,160 864,168 864,180 648,180 648,188 644,188 644,196 640,196 640,204 636,204 636,216 632,216 632,220 748,220 748,216 752,216 752,212 756,212 756,208 760,208 768,196 776,196 780,204 788,204 792,212 800,212 800,216 804,216 804,220 816,228 816,240 800,244 800,256 796,256 796,276 792,276 792,296 788,296 788,312 784,312 784,324 780,324 780,332 776,332 772,348 764,352 764,360 760,360 760,364 752,364 752,368 744,368 744,372 732,372 732,376 708,376 708,380 700,380 700,376 692,372 692,360 688,360 680,348 672,348 672,344 664,344 664,340 652,340 652,336 624,332 624,320 628,320 628,316 632,316 632,320 680,320 680,324 720,324 720,320 728,320 728,312 732,312 732,304 736,304 740,272 744,272 744,248 748,248 748,236 624,236 624,240 620,240 620,248 616,248 616,256 612,256 612,264 608,264 608,272 604,272 596,284 568,284 568,280 552,280 552,272 548,272 548,268 552,268 552,260 556,260 556,252 560,252 560,244 564,244 568,228 576,224 576,212 580,212 580,204 584,204 584,196 588,196 592,180 512,180 512,184 500,184 500,172 496,172 496,164 500,164 500,160 512,160 512,164 788,164 788,160 792,160 792,156 796,156 796,152 800,152 800,148 804,148 804,144 808,144",
        "556,12 564,12 564,16 576,16 576,20 584,20 584,24 592,24 592,28 600,28 600,32 608,32 608,36 748,36 748,28 752,28 760,16 768,16 768,12 772,12 772,16 780,16 788,28 796,28 796,32 808,40 808,56 800,56 800,60 796,60 796,144 792,144 792,148 784,148 784,152 752,152 752,148 744,144 744,132 608,132 608,148 600,148 600,152 560,152 560,148 556,148",
        "1496,272 1572,272 1572,240 1544,240 1544,236 1536,232 1536,120 1532,120 1532,144 1528,144 1528,188 1524,188 1524,208 1520,208 1520,220 1516,220 1516,232 1512,232 1512,240 1508,240 1508,244 1504,244 1504,252 1496,256",
        "1584,84 1600,88 1600,92 1604,92 1608,100 1616,100 1616,104 1620,104 1620,112 1624,112 1624,52 1568,52 1568,104 1580,96 1580,88 1584,88",
        "1612,344 1624,344 1624,348 1684,348 1684,296 1640,296 1640,300 1636,300 1636,296 1632,296 1632,288 1628,288 1628,280 1624,280 1624,284 1612,292",
        "1628,188 1632,188 1632,172 1628,172 1628,164 1624,164 1624,116 1612,124 1612,260 1616,260 1616,244 1620,244 1620,232 1624,232",
        "1632,276 1640,276 1640,280 1684,280 1684,236 1656,236 1652,252 1640,260 1640,268 1636,268",
        "1568,208 1572,208 1572,124 1564,120 1564,212 1568,212",
        "1672,88 1744,88 1744,52 1672,52",
        "1532,104 1536,104 1536,52 1532,52",
        "608,116 744,116 744,52 608,52",
        "1672,140 1744,140 1744,104 1672,104",
        "1088,168 1208,168 1208,140 1088,140",
        "1500,180 1504,180 1504,120 1500,120",
        "1088,212 1208,212 1208,184 1088,184",
        "1668,220 1684,220 1684,204 1676,204",
        "1088,256 1208,256 1208,228 1088,228",
        "1500,328 1572,328 1572,288 1500,288"
    ])[0]
}



private let evaPoseCount = 64

private func evaDigit(_ mark: String) -> Int {
    switch mark {
    case "0": return 0
    case "1": return 1
    case "2": return 2
    case "3": return 3
    case "4": return 4
    case "5": return 5
    case "6": return 6
    case "7": return 7
    case "8": return 8
    default: return 9
    }
}

private func evaHairPoint(_ lock: Int, _ x: Double, _ y: Double, _ phase: Double) -> DashPoint {
    var bend = 0.0
    var delay = 0.0
    var dx = 0.0
    var dy = 0.0
    if lock == 1 {
        bend = smoothstep((145.0 - x) / 131.0)
        delay = 0.3
        dx = -1.8
        dy = 10.5
    } else if lock == 2 {
        bend = smoothstep((x - 430.0) / 144.0)
        delay = 1.35
        dx = -1.4
        dy = 12.2
    } else {
        let root = dMax(449.0, 445.0 + (y - 276.0) * 0.095)
        bend = smoothstep((y - 300.0) / 128.0) * smoothstep((x - root) / 12.0)
        delay = 2.45
        dx = 8.0
        dy = 3.4
    }
    let wave = bend * (0.84 * dSin(phase - 1.3 * bend + delay) + 0.16 * dSin(2.0 * phase - 1.9 * bend + delay))
    return DashPoint(x: x + dx * wave, y: y + dy * wave)
}

private func evaOutlines(_ lock: Int, _ contours: [String]) -> [DashPath] {
    let count = lock == 0 ? 1 : evaPoseCount
    var poses: [DashPath] = []
    var phases: [Double] = []
    for i in 0..<count {
        poses.append(DashPath())
        phases.append(toDouble(i) * 2.0 * DASH_PI / toDouble(count))
    }
    for contour in contours {
        var first = true
        var x = 0.0
        var coordinate = 0
        let pairs = contour + " "
        for glyph in pairs {
            let mark = "\(glyph)"
            if mark == "," {
                x = toDouble(coordinate) * 0.25
                coordinate = 0
            } else if mark == " " {
                let y = toDouble(coordinate) * 0.25
                for i in 0..<count {
                    let point = lock == 0 ? DashPoint(x: x, y: y) : evaHairPoint(lock, x, y, phases[i])
                    if first {
                        poses[i].moveTo(point.x, point.y)
                    } else {
                        poses[i].lineTo(point.x, point.y)
                    }
                }
                first = false
                coordinate = 0
            } else {
                coordinate = coordinate * 10 + evaDigit(mark)
            }
        }
        for path in poses {
            path.close()
        }
    }
    return poses
}
