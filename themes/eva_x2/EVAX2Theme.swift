// Copyright (c) 2026 SilenceXSJ
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).
// Modified 2026-12-10 for the unofficial EVA theme collection.
// Evangelion character rights remain with their respective owners.
// Generated from src/EVATheme.swift.j2 by scripts/build_themes.py.
import Foundation

// @ninebot-theme
// id: eva_x2
// swiftCase: evaX2
// kotlinCase: EVA_X2
// tier: community
// order: 1122
// name: EVA X2 · 贰号机
// shortTag: 兽化暴走
// subtitle: 交叉斩击撕开座舱，贰号机解除拘束
// description: 选中主题即触发贰号机的交叉斩击与碎片过场。红甲、四眼与刀锋在暴走座舱中随出力和氮气点亮。任意档位或无档位信号时均可使用。
// author: SilenceXSJ
// authorUrl: https://github.com/SilenceXSJ
// appearance: dark
// brands: all
// screens: all
// tags: scifi, mechanical, racing
// entry: drawEVAX2Theme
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



private let evaX2 = AsukaStagePalette(
    kind: AsukaStage.X2, code: "02", nameplate: evaNameplateX2(), kanjiTitle: "獣 化 暴 走", engTag: "CODE:777",
    bgKanji: ["暴", "走", "極"], bgNum: "777",
    primary: rgba(255.0, 42.0, 48.0), secondary: rgba(24.0, 255.0, 138.0), danger: rgba(255.0, 186.0, 20.0),
    bgGlow: rgba(180.0, 18.0, 16.0), coreWhite: rgba(255.0, 248.0, 232.0),
    powerBadge: "限界突破 // BEAST", footerStatus: "CODE 777 // EVA-02", compactFooterStatus: "EVA-02 // 777",
    syncBase: 1.0, portraitH: 392.0, portraitOffset: -5.0,
    portraitAspect: 670.0 / 900.0
)


private let evaBlack = rgba(4.0, 5.0, 7.0)
private let evaGreen = rgba(24.0, 255.0, 138.0)
private let evaRed = rgba(255.0, 44.0, 58.0)
private let evaAmber = rgba(255.0, 154.0, 36.0)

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

private func evaLayout(_ ctx: DashThemeContext) -> EVAFrame {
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
                          mapMix: mapMode ? stage.navMixEase : 0.0)
}


public func drawEVAX2Theme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    // The host advances its reactive state inside beginReactiveThemeFrame.
    // Capture the opening clock first so a vehicle gear change cannot restart it.
    let selected = reactiveFX.activeThemeKey == "eva_x2"
    let lastStamp = reactiveFX.lastStamp
    let previousPhase = reactiveFX.ambientPhase
    let ctx = beginReactiveThemeFrame(themeKey: "eva_x2", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let current = evaX2
    let duration = 1.18
    let continuing = selected && ctx.now >= lastStamp
    let elapsed = continuing ? dMin(duration, previousPhase * duration + (ctx.now - lastStamp)) : 0.0
    reactiveFX.ambientPhase = elapsed / duration
    let frame = evaLayout(ctx)
    let changing = elapsed < duration
    if changing {
        renderAsukaGearTransition(canvas, frame, current, current, elapsed / duration)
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
    let x = f.preferredPortraitX - width * 0.5
    let y = bottom + travel * dSin(f.ctx.now * (rei ? 1.05 : 2.4)) - height

    return DashRect(x: dClamp(x, lane.minX, lane.maxX - width), y: y, width: width, height: height)
}


private func evaPortrait(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ rect: DashRect, _ spin: Double, _ lite: Bool) {
    guard rect.height > 0.0 else { return }
    let m = f.ctx.metrics
    let nitro = f.ctx.fx.nitroMix
    c.save()
    c.clipRect(rect: DashRect(x: f.stage.workRect.x, y: f.stage.workRect.y, width: f.stage.workRect.width, height: f.deck.height))
    if lite {
        asukaSpriteDraw(c, "eva_stage_x2", asukaSpriteRoot(rect, 670.0, 900.0, spin))
        c.restore()
        return
    }
    c.drawRadialGlow(cx: rect.midX, cy: rect.maxY - rect.height * 0.56, radius: rect.height * (g.kind == AsukaStage.X1 ? 0.38 : 0.52),
                     innerColor: withAlpha(g.primary, 0.24), outerColor: withAlpha(g.primary, 0.0))
    evaUnit02(c, f, g, rect, spin, nitro)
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



private struct EVALens {
    let x: Double
    let y: Double
    let radius: Double
}


private let evaUnit02Lenses = [
    EVALens(x: 0.237, y: 0.337, radius: 0.011),
    EVALens(x: 0.254, y: 0.355, radius: 0.011),
    EVALens(x: 0.309, y: 0.318, radius: 0.016),
    EVALens(x: 0.331, y: 0.333, radius: 0.014)
]


private func asukaX1ClipOutMap(_ c: DashCanvas, _ f: EVAFrame) {
    // The navigation widget clips its sliding tile to this physical rectangle.
    let glass = evaFramePath(f.screen)
    glass.addRect(evaNavViewportSlot(f).rect)
    c.clipPath(path: glass, evenOdd: true)
}


private func evaArmor(_ c: DashCanvas, _ name: String, _ pose: AsukaSpritePose, _ nitro: Double) {
    asukaSpriteDraw(c, name, pose)
    c.clearShadow()
    if nitro > 0.0 {
        asukaSpriteDraw(c, name, pose, 0.28 * nitro, true)
    }
}


private func evaUnit02(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette, _ rect: DashRect, _ spin: Double, _ nitro: Double) {
    let t = f.ctx.now
    let energy = evaEnergy(f)
    let base = asukaSpriteRoot(rect, 670.0, 900.0, 0.0)
    let degrees = spin * 180.0 / DASH_PI
    let breath = 1.0 + 0.006 * dSin(t * 2.0 * DASH_PI / 3.40)
    // Two damped lateral beats inside a 160 ms window, at most once per 4.7 s.
    let window = dClamp(dRem(t, 4.7) / 0.16, 0.0, 1.0)
    let envelope = dSin(window * DASH_PI)
    let shake = mPx(f.ctx.metrics, 0.9) * smoothstep((energy - 0.85) / 0.12) * envelope * dSin(window * 4.0 * DASH_PI)
    let pose = asukaSpriteJoint(base, 335.0, 891.0, degrees, 1.0, breath, shake / base.unit)
    c.setShadow(blur: rect.height * (0.021 + 0.013 * nitro), color: withAlpha(g.primary, 0.82 + 0.18 * nitro))
    evaArmor(c, "eva_stage_x2", pose, nitro)
    let pulse = dLerp(energy * (0.73 + 0.15 * dSin(t * 6.2)), 1.0, nitro)
    let ink = evaGreen
    for i in 0..<evaUnit02Lenses.count {
        let lens = evaUnit02Lenses[i]
        let x = lens.x * pose.w
        let y = lens.y * pose.h
        asukaSpriteGlow(c, pose, x, y, lens.radius * pose.h * (1.32 + 1.10 * nitro), ink, pulse)
        if i == 0 {
            let length = pose.h * 0.094
            let start = asukaSpritePoint(pose, x, y)
            let end = asukaSpritePoint(pose, x - length, y + length * 0.20)
            let ray = DashPath()
            evaStreak(ray, start.x, start.y, end.x - start.x, end.y - start.y, length * pose.unit * 0.087)
            c.fillPath(path: ray, color: withAlpha(ink, 0.63 + 0.30 * pulse))
            c.fillCircle(cx: start.x, cy: start.y, radius: rect.height * 0.0041, color: g.coreWhite)
        }
    }
    evaWeaponLight(c, pose, true, pulse)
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



private struct AsukaHydraulicPin {
    let x: Double
    let y: Double
    let angle: Double
    let rod: DashPath
    let shell: DashPath
    let bevel: DashPath
    let vents: DashPath
    let latch: DashPath
    let exhaust: DashPath
}

private func evaPin(_ x: Double, _ y: Double, _ angle: Double) -> AsukaHydraulicPin {
    let vents = DashPath()
    for i in 0..<3 {
        let dx = 5.0 + 3.8 * toDouble(i)
        vents.addPath(evaContour([dx, -3.5, dx + 2.0, -3.5, dx - 0.5, 3.5, dx - 2.5, 3.5], true, angle))
    }
    return AsukaHydraulicPin(x: x, y: y, angle: angle,
                             rod: evaContour([-30.0, -2.8, -9.0, -2.8, -9.0, 2.8, -30.0, 2.8], true, angle),
                             shell: evaContour([-12.0, -6.0, 15.0, -6.0, 19.0, -2.0, 19.0, 5.5, -10.0, 5.5, -14.0, 1.0], true, angle),
                             bevel: evaContour([-12.0, -6.0, 15.0, -6.0, 12.0, -3.0, -10.0, -3.0], true, angle), vents: vents,
                             latch: evaContour([-8.0, -2.0, 0.0, -2.0, 0.0, 3.0, -8.0, 3.0], true, angle),
                             exhaust: evaContour([-60.0, -7.0, -29.0, -2.6, -29.0, 2.6, -48.0, 4.0], true, angle))
}

private let evaPins = [evaPin(-114.0, 34.0, -0.52), evaPin(127.0, 29.0, 0.44),
                             evaPin(-128.0, 239.0, -0.26), evaPin(137.0, 97.0, 0.28),
                             evaPin(126.0, 294.0, -0.43)]

private func evaBeastRestraints(_ c: DashCanvas, _ f: EVAFrame, _ g: AsukaStagePalette) {
    let t = f.ctx.now
    let energy = evaEnergy(f)
    evaTruss(c, -152.0, 21.0, -130.0, 106.0, 12.0, 6, g.primary)
    evaTruss(c, 141.0, 220.0, 104.0, 348.0, 15.0, 7, g.primary)
    for i in 0..<evaPins.count {
        let pin = evaPins[i]
        let beat = dSin(t * 3.8 + toDouble(i) * 2.1)
        let drift = (3.8 * beat + 0.65 * dSin(t * 29.0 + toDouble(i))) * energy
        c.save()
        c.translate(dx: pin.x + drift * dCos(pin.angle), dy: pin.y + drift * dSin(pin.angle))
        c.fillPath(path: pin.exhaust, color: withAlpha(g.primary, 0.16 + 0.07 * beat))
        c.fillPath(path: pin.rod, color: mixColor(evaAmber, evaBlack, 0.41))
        c.fillPath(path: pin.shell, color: rgba(54.0, 27.0, 28.0))
        c.strokePath(path: pin.shell, color: g.danger, lineWidth: 1.8)
        c.fillPath(path: pin.bevel, color: withAlpha(g.coreWhite, 0.57))
        c.fillPath(path: pin.vents, color: withAlpha(evaAmber, 0.87))
        c.fillPath(path: pin.latch, color: g.secondary)
        c.restore()
    }
    for i in 0..<4 {
        let sign = i % 2 == 0 ? -1.0 : 1.0
        let y = 96.0 + 56.0 * toDouble(i)
        let arc = DashPath()
        for j in 0...6 {
            let step = toDouble(j)
            let zig = (j % 2 == 0 ? -1.0 : 1.0) * (7.0 + 3.6 * dSin(t * 25.0 + step + toDouble(i)))
            let x = sign * (151.0 - 13.0 * step)
            let py = y + step * 2.6 + zig
            if j == 0 {
                arc.moveTo(x, py)
            } else {
                arc.lineTo(x, py)
            }
        }
        let flash = energy * (0.68 + 0.29 * dSin(t * 29.0 + 2.3 * toDouble(i)))
        c.strokePath(path: arc, color: withAlpha(g.secondary, flash * 0.31), lineWidth: 5.3, join: DashLineJoin.bevel)
        c.strokePath(path: arc, color: withAlpha(g.secondary, flash), lineWidth: 2.2)
    }
}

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
    evaBeastRestraints(c, f, g)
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
    evaXSlashShatter(c, shift)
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



private func evaXSlashShatter(_ c: DashCanvas, _ s: EVAShift) {
    let f = s.frame
    let m = f.ctx.metrics
    let p = s.p
    let t = f.ctx.now
    let explode = evaQuart((p - 0.20) / 0.68)
    let shake = p > 0.16 && p < 0.72 ? mPx(m, 7.0) * (1.0 - (p - 0.16) / 0.56) : 0.0
    let dx = shake * dSin(t * 110.0)
    let dy = shake * dCos(t * 128.0)
    c.fillRect(rect: f.screen, color: evaBlack)
    if p <= 0.20 {
        evaScene(c, f, s.old, s.hud, 1.0, dx, dy)
    } else {
        evaScene(c, f, s.new, s.hud, 1.12 - 0.12 * explode, dx, dy)
        if p < 0.86 {
            evaShards(c, s, explode, dx, dy)
        }
    }
    if p < 0.45 {
        let alpha = dClamp((0.45 - p) / 0.23, 0.0, 1.0)
        for i in 0..<2 {
            let progress = dClamp((p - toDouble(i) * 0.06) / (i == 0 ? 0.26 : 0.22), 0.0, 1.0)
            let u = 1.0 - progress
            let len = 1.0 - u * u * u
            let x = i == 0 ? dx : f.screen.maxX + dx
            let ex = x + (i == 0 ? 1.0 : -1.0) * f.screen.width * len
            let ey = dy + f.screen.height * len
            let col = i == 0 ? s.new.secondary : s.new.primary
            c.drawLine(x1: x, y1: dy, x2: ex, y2: ey, color: withAlpha(col, alpha), width: mLine(m, 14.0 * alpha))
            c.drawLine(x1: x, y1: dy, x2: ex, y2: ey, color: withAlpha(s.new.coreWhite, alpha), width: mLine(m, 4.5 * alpha))
        }
    }
    if p >= 0.18 && p < 0.28 {
        let flash = 1.0 - dAbs(p - 0.23) / 0.05
        c.fillRect(rect: f.screen, color: rgba(230.0, 255.0, 245.0, 0.58 * flash))
    }
    if p > 0.16 && p < 0.88 {
        let a = dSin((p - 0.16) / 0.72 * DASH_PI)
        for i in 0..<8 {
            let bolt = DashPath()
            bolt.moveTo(f.screen.midX + dx, f.screen.midY + dy)
            for j in 1...4 {
                let angle = toDouble(i) * DASH_PI / 4.0 + 0.18 + 0.22 * dSin(t * 55.0 + toDouble(i * 9 + j * 5))
                let r = mPx(m, toDouble(j) * 105.0 * explode)
                bolt.lineTo(f.screen.midX + dx + r * dCos(angle), f.screen.midY + dy + r * dSin(angle) * 0.72)
            }
            c.strokePath(path: bolt, color: withAlpha(s.new.secondary, a), lineWidth: mLine(m, 3.2))
            c.strokePath(path: bolt, color: withAlpha(s.new.coreWhite, a), lineWidth: mLine(m, 1.4))
        }
    }
    evaShiftTitle(c, s, "BACK DOOR // CODE: 777", 0.14, 0.86)
}

private func evaShards(_ c: DashCanvas, _ s: EVAShift, _ explode: Double, _ dx: Double, _ dy: Double) {
    let f = s.frame
    let m = f.ctx.metrics
    let radius = evaDistance(f.screen.width, f.screen.height)
    let fade = dClamp((0.86 - s.p) / 0.41, 0.0, 1.0)
    // Twelve fragments keep independent trajectories and rims while sharing two lite passes.
    let evenMask = DashPath()
    let oddMask = DashPath()
    let rims = [DashPath(), DashPath()]
    var hasEven = false
    var hasOdd = false
    for i in 0..<12 {
        let a = toDouble(i) * DASH_PI / 6.0 - 0.20
        let mid = a + DASH_PI / 12.0
        let spin = explode * (i % 2 == 0 ? 1.0 : -1.0) * (0.28 + 0.10 * toDouble(i % 4))
        let dist = explode * mPx(m, 360.0 + 140.0 * toDouble(i % 3))
        let ox = dx + dist * dCos(mid)
        let oy = dy + dist * dSin(mid)
        let x = f.screen.midX + ox
        let y = f.screen.midY + oy
        let bx = x + radius * dCos(a + spin)
        let by = y + radius * dSin(a + spin)
        let ex = x + radius * dCos(a + DASH_PI / 6.0 + spin)
        let ey = y + radius * dSin(a + DASH_PI / 6.0 + spin)
        if dMax(x, dMax(bx, ex)) < 0.0 || dMin(x, dMin(bx, ex)) > f.screen.width || dMax(y, dMax(by, ey)) < 0.0 || dMin(y, dMin(by, ey)) > f.screen.height {
            continue
        }
        let shard = DashPath()
        shard.moveTo(x, y)
        shard.lineTo(bx, by)
        shard.lineTo(ex, ey)
        shard.close()
        if i % 2 == 0 {
            evenMask.addPath(shard)
            rims[0].addPath(shard)
            hasEven = true
        } else {
            oddMask.addPath(shard)
            rims[1].addPath(shard)
            hasOdd = true
        }
    }
    let origin = DashPoint(x: f.screen.midX, y: f.screen.midY)
    let at = DashPoint(x: origin.x + dx, y: origin.y + dy)
    if hasEven {
        let lens = AsukaX1Projection(origin: origin, at: at, scale: 1.0 + 0.24 * explode)
        c.save()
        c.clipPath(path: evenMask)
        evaScene(c, f, s.old, s.hud, 1.0, 0.0, 0.0, 0.26 * explode, camera: lens, lite: true)
        c.restore()
    }
    if hasOdd {
        let lens = AsukaX1Projection(origin: origin, at: at, scale: 1.0 + 0.36 * explode)
        c.save()
        c.clipPath(path: oddMask)
        evaScene(c, f, s.old, s.hud, 1.0, 0.0, 0.0, -0.26 * explode, camera: lens, lite: true)
        c.restore()
    }
    c.strokePath(path: rims[0], color: withAlpha(s.new.secondary, 0.90 * fade), lineWidth: mLine(m, 2.2))
    c.strokePath(path: rims[1], color: withAlpha(s.new.primary, 0.90 * fade), lineWidth: mLine(m, 2.2))
}

// Fixed Mincho outlines give the status plates the same metrics on both platforms.


private func evaNameplateX2() -> DashPath {
    return evaOutlines(0, [
        "1020,8 1024,8 1024,12 1036,12 1036,16 1044,16 1044,20 1056,20 1056,24 1064,24 1064,28 1236,28 1236,24 1244,20 1244,12 1248,12 1248,8 1256,8 1256,12 1264,12 1268,20 1276,20 1280,28 1288,28 1288,32 1292,32 1292,40 1296,40 1296,44 1292,44 1292,52 1284,52 1284,56 1280,56 1280,116 1284,116 1280,132 1284,132 1284,136 1292,136 1300,148 1308,148 1308,152 1316,156 1316,168 1292,168 1292,172 1300,172 1308,184 1316,184 1316,188 1320,188 1320,192 1324,192 1324,196 1328,196 1336,208 1332,208 1332,212 1220,212 1220,216 1224,216 1228,224 1236,224 1236,228 1252,232 1252,236 1264,236 1264,240 1276,240 1276,244 1336,248 1340,256 1336,256 1336,264 1328,264 1328,272 1320,276 1320,284 1316,284 1312,300 1296,300 1296,296 1288,296 1288,292 1280,292 1280,288 1264,284 1260,276 1252,276 1248,284 1236,284 1236,280 1232,280 1232,284 1224,284 1224,288 1212,288 1212,296 1232,296 1232,300 1256,304 1256,308 1264,308 1264,312 1272,312 1272,316 1280,320 1280,328 1284,328 1284,360 1280,360 1272,372 1260,372 1260,368 1252,368 1252,364 1248,364 1248,360 1244,360 1244,356 1240,356 1240,352 1236,352 1236,348 1232,348 1232,344 1228,344 1220,332 1212,332 1208,324 1200,324 1200,320 1196,320 1196,316 1188,316 1184,308 1176,308 1176,356 1172,356 1172,364 1168,364 1164,372 1156,372 1156,376 1144,376 1144,380 1116,380 1116,372 1112,372 1112,356 1108,356 1104,348 1080,344 1076,336 1072,336 1072,340 1064,340 1064,344 1056,344 1056,348 1048,348 1048,352 1040,352 1040,364 1036,364 1032,372 1024,372 1024,368 1020,368 1020,360 1016,360 1016,348 1012,348 1012,336 1008,336 1004,312 1020,312 1020,308 1048,308 1048,304 1068,304 1068,300 1080,300 1080,296 1076,296 1076,288 1072,288 1072,276 1068,276 1068,268 1064,268 1064,264 1056,264 1052,272 1044,272 1044,276 1036,276 1036,280 1028,280 1028,284 1020,284 1020,288 1012,288 1012,292 1000,292 1000,296 988,296 988,300 976,300 976,304 968,304 968,300 964,300 964,292 968,292 968,288 976,288 980,280 988,280 992,272 1000,272 1008,260 1016,260 1016,256 1020,256 1020,252 1024,252 1024,248 1028,248 1028,244 1032,244 1032,240 1036,240 1036,236 1040,236 1040,232 1044,232 1044,228 1056,220 1056,212 988,212 988,216 980,216 980,212 976,212 976,192 984,192 984,196 1072,196 1072,168 1008,168 1008,172 1004,172 1004,168 996,164 996,152 1000,152 1000,148 1008,148 1008,152 1072,152 1072,128 1068,128 1068,136 1020,136",
        "188,16 196,16 196,20 204,20 204,24 216,24 216,28 224,28 224,32 232,32 232,36 240,36 240,40 244,40 244,52 240,52 240,56 224,56 224,60 220,60 220,64 208,72 216,84 224,84 224,88 228,88 228,92 240,100 240,112 228,120 228,124 236,124 236,128 268,128 268,20 316,20 316,24 328,24 336,44 352,48 356,56 364,56 364,60 372,64 372,72 376,72 376,80 380,80 380,92 376,92 376,104 372,104 368,112 372,112 376,120 384,120 384,124 396,132 396,140 392,140 392,144 320,144 320,172 324,172 328,204 332,204 336,228 340,228 340,236 344,236 344,248 348,248 348,256 356,260 360,276 364,276 364,280 368,280 368,284 372,284 372,288 376,288 376,292 380,292 388,304 396,304 396,308 400,308 400,320 388,328 388,336 384,336 384,344 380,344 380,356 376,356 376,368 372,368 372,372 364,372 364,368 352,360 352,352 348,352 348,344 344,344 344,336 340,336 340,328 336,328 336,320 332,320 332,308 328,308 328,296 324,296 324,280 320,280 320,264 316,264 312,212 308,212 308,220 304,220 304,236 300,236 300,252 296,252 292,280 288,280 288,288 284,288 284,296 280,296 280,304 276,304 272,320 268,320 268,324 260,328 260,336 256,336 256,340 252,340 252,344 248,344 248,348 244,348 244,352 240,352 240,356 236,356 228,368 220,368 212,380 204,380 204,376 200,376 200,368 204,368 204,364 176,364 176,360 172,360 172,352 96,352 96,368 92,368 92,372 80,372 80,376 56,376 56,372 48,368 48,252 52,252 52,248 40,248 40,252 32,252 32,248 28,248 28,228 40,228 40,232 200,232 204,224 188,224 188,220 184,220 184,212 88,212 88,220 84,220 80,228 44,228 44,224 40,224 40,76 48,76 48,80 64,84 64,80 60,80 60,68 56,68 56,56 52,56 48,40 40,36 40,24 48,20 48,24 56,24 56,28 64,28 64,32 72,32 72,36 80,36 84,44 92,44 92,48 96,48 96,56 100,56 104,72 100,72 100,80 96,80 96,88 92,88 88,96 160,96 160,88 164,88 164,80 168,80 168,72 172,72 172,64 176,64 176,52 180,52 180,40 184,40 184,24 188,24",
        "1596,16 1632,16 1632,20 1656,20 1656,24 1664,24 1664,40 1648,44 1648,80 1700,80 1700,76 1712,68 1712,60 1716,60 1724,48 1740,52 1740,56 1744,56 1748,64 1756,64 1756,68 1760,68 1768,80 1776,80 1776,88 1780,88 1776,96 1648,96 1648,148 1728,148 1728,144 1732,144 1732,136 1736,136 1736,132 1740,132 1740,128 1744,128 1752,116 1760,116 1760,120 1768,120 1776,132 1784,132 1792,144 1800,144 1800,148 1808,152 1808,164 1648,164 1648,224 1692,224 1692,220 1696,220 1696,216 1708,208 1708,200 1712,200 1716,192 1732,192 1732,196 1736,196 1744,208 1752,208 1752,212 1756,212 1756,216 1760,216 1760,220 1772,228 1772,240 1648,240 1648,316 1768,316 1768,312 1804,312 1808,320 1804,320 1804,324 1800,324 1800,328 1788,336 1780,368 1668,368 1668,364 1636,364 1636,360 1612,356 1612,352 1596,348 1592,340 1584,340 1584,336 1580,336 1580,332 1576,332 1576,328 1572,328 1572,324 1568,324 1568,320 1556,312 1552,296 1544,292 1544,284 1540,284 1540,276 1536,276 1536,280 1532,280 1532,288 1528,288 1528,296 1524,296 1524,300 1520,300 1520,308 1512,312 1512,320 1508,320 1508,324 1504,324 1504,328 1500,328 1500,332 1496,332 1496,336 1492,336 1492,340 1488,340 1488,344 1484,344 1476,356 1468,356 1468,360 1464,360 1456,372 1448,372 1448,376 1436,376 1436,364 1440,364 1440,360 1444,360 1444,352 1456,344 1460,328 1468,324 1468,316 1472,316 1472,308 1476,308 1476,300 1480,300 1480,288 1484,288 1484,276 1488,276 1488,264 1492,264 1492,252 1496,252 1496,232 1500,232 1500,212 1504,212 1504,180 1548,184 1548,188 1564,188 1564,192 1572,192 1572,204 1556,212 1556,224 1552,224 1552,236 1548,236 1548,256 1552,256 1552,264 1560,268 1560,276 1564,276 1564,280 1568,280 1576,292 1584,292 1588,300 1596,300 1596,164 1460,164 1460,168 1452,168 1452,164 1448,164 1448,144 1460,144 1460,148 1596,148 1596,96 1492,96 1492,100 1484,100 1484,96 1480,96 1480,84 1476,84 1480,76 1492,76 1492,80 1596,80",
        "668,16 672,16 672,20 712,20 712,24 728,24 728,28 732,28 732,40 716,48 716,180 720,180 720,176 724,176 724,168 728,168 728,164 732,164 732,160 736,160 736,156 740,156 740,152 752,144 752,136 764,128 764,120 768,120 768,116 772,116 772,108 780,104 780,96 784,96 784,88 788,88 792,72 804,72 804,76 812,76 816,84 832,88 836,96 844,96 844,100 856,108 856,120 852,120 852,124 828,124 828,128 824,128 824,132 820,132 820,136 816,136 808,148 800,148 800,152 796,152 792,160 784,160 776,172 768,172 768,176 764,176 764,180 756,180 752,188 744,188 744,192 728,196 724,204 716,204 716,324 788,324 788,320 800,320 800,312 804,312 804,304 808,304 808,292 812,292 812,284 816,284 816,272 820,272 820,260 824,260 824,248 828,248 832,224 844,224 844,284 840,284 840,312 844,312 844,316 852,316 852,320 860,324 860,332 864,332 864,340 860,340 860,352 856,352 852,360 844,360 844,364 828,364 828,368 692,368 692,364 680,364 680,360 668,352 668,344 664,344 664,20 668,20",
        "588,12 604,12 604,16 616,16 616,20 644,24 644,28 652,28 652,32 656,32 656,40 652,40 648,48 636,48 636,56 632,56 632,64 628,64 628,72 624,72 624,80 620,80 616,96 608,100 604,116 600,116 600,120 596,120 596,128 592,128 592,132 600,132 600,136 612,136 612,140 616,140 616,152 612,152 612,156 604,156 604,364 600,364 600,372 596,372 596,376 552,376 552,368 548,368 548,348 552,348 552,184 548,184 548,188 544,188 544,192 540,192 540,196 536,196 528,208 520,208 520,212 516,212 508,224 496,224 492,216 496,216 496,208 504,204 504,196 512,192 512,184 520,180 524,164 532,160 532,152 536,152 536,144 540,144 540,136 544,136 544,128 548,128 548,120 552,120 552,112 556,112 556,100 560,100 560,92 564,92 564,84 568,84 568,72 572,72 572,60 576,60 576,48 580,48 580,36 584,36 584,16 588,16",
        "1128,216 1152,216 1152,220 1180,220 1180,224 1188,224 1188,236 1184,236 1184,240 1176,240 1176,288 1180,288 1180,284 1192,276 1192,268 1196,268 1196,260 1200,260 1204,244 1216,244 1216,240 1208,236 1208,228 1200,224 1200,216 1196,216 1196,212 1116,212 1116,216 1112,216 1112,220 1108,220 1108,224 1104,224 1104,228 1100,228 1100,232 1096,232 1096,236 1092,236 1092,240 1080,248 1080,252 1088,252 1088,256 1100,256 1104,264 1112,264 1112,272 1116,272 1116,288 1112,288 1112,292 1116,292 1116,288 1128,288 1128,232 1124,232 1124,220 1128,220",
        "56,252 64,252 64,256 72,256 72,260 80,260 80,264 88,264 88,268 96,268 96,272 172,272 172,268 176,268 176,264 180,264 188,252 200,252 204,260 212,260 212,264 216,264 216,268 228,276 228,288 216,296 216,340 224,340 224,332 228,332 228,324 232,324 232,316 236,316 236,308 240,308 240,296 244,296 244,284 248,284 248,272 252,272 252,256 256,256 256,248 56,248",
        "100,16 112,16 112,20 120,20 120,24 136,28 136,32 140,32 140,36 144,36 144,40 156,48 156,56 160,56 160,68 156,68 156,76 152,76 152,84 148,84 148,88 140,88 140,92 124,92 124,88 120,88 120,80 116,80 116,60 112,60 112,48 108,48 108,40 104,40 104,32 100,32 100,24 96,24",
        "340,116 344,116 344,112 336,108 336,80 332,80 332,64 328,64 328,52 324,52 324,44 320,44 320,52 316,52 316,128 332,128",
        "264,172 268,172 268,144 236,144 236,148 228,148 232,216 236,216 236,220 240,220 240,224 244,224 252,236 260,236 260,212 264,212",
        "1284,172 1288,172 1288,168 1224,168 1224,196 1264,196 1264,192 1268,192 1268,188 1272,188 1272,184 1276,184",
        "1256,140 1260,140 1260,136 1232,136 1232,128 1224,128 1224,152 1252,152 1252,148 1256,148",
        "1096,332 1128,332 1128,308 1124,308 1124,312 1116,312 1112,320 1096,324",
        "1068,68 1232,68 1232,44 1068,44",
        "1068,112 1232,112 1232,84 1068,84",
        "88,144 112,144 112,112 88,112",
        "156,144 184,144 184,112 156,112",
        "1120,152 1180,152 1180,128 1120,128",
        "88,196 112,196 112,160 88,160",
        "156,196 184,196 184,160 156,160",
        "1120,196 1180,196 1180,168 1120,168",
        "96,336 172,336 172,288 96,288"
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
