-- GOMITATA (stella R, melee): la gomitata cortissima e durissima resta. Al primo colpo e poi ogni quattro
-- ai due lati del nemico spuntano due GOMITONI giganti di gommapiuma con la manica a righe, come in una
-- fila affollatissima: "PERMESSO!" spinge quello di destra (il cerchio avvisa), "SCUSI!" quello di
-- sinistra, avanti e indietro. Poi tutti e due si tirano indietro, "FATE LARGO!", e lo stringono a
-- sandwich: il nemico schizza in alto come un tappo, "POP!", tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(200, 140, 100)
	local SLEEVE = Color3.fromRGB(80, 90, 110)
	local PAD = Color3.fromRGB(255, 130, 60)

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			return
		end
		p.Size = Vector3.new(v.Magnitude, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function crowd(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local c = G.fxColor(item.fx, PAD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local arms = {}
		for i = 1, 2 do
			arms[i] = {
				up = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.3 * s, 1.3 * s), color = item.colors[2] or SLEEVE, life = L }),
				band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4 * s, 1.4 * s), color = Color3.new(1, 1, 1), life = L }),
				fore = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.1 * s, 1.1 * s), color = item.colors[1] or SKIN, life = L }),
				pad = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9) * s, color = c, life = L }),
				off = 5,
				h = -4,
			}
		end
		S.loop(function()
			if not arms[1].pad.Parent then
				return false
			end
			for i = 1, 2 do
				local a = arms[i]
				local sg = (i == 1) and 1 or -1
				local E = P + side * (sg * a.off) + UP * (2.4 + a.h)
				local out = side * sg
				local sh = E + (out * 2.2 + d * 1.6 + UP * 1.2) * s
				local hand = E + (out * 2.2 - d * 1.6 - UP * 0.4) * s
				rod(a.up, E, sh, 1.3 * s)
				a.band.CFrame = CFrame.lookAt(E:Lerp(sh, 0.55), sh) * CFrame.Angles(0, math.pi / 2, 0)
				rod(a.fore, E, hand, 1.1 * s)
				a.pad.CFrame = CFrame.new(E)
			end
			return true
		end, L)
		local function move(i, key, to, t)
			local a = arms[i]
			local from = a[key]
			S.anim(t, function(x)
				a[key] = from + (to - from) * x
			end)
		end
		local function nudge(i, txt)
			local sg = (i == 1) and 1 or -1
			move(i, "off", 1.6, 0.12)
			G.after(0.14, function()
				move(i, "off", 4.5, 0.25)
			end)
			S.say(P + side * (sg * 4) + UP * 6, txt, Color3.new(1, 1, 1), 0.6)
			if u.alive then
				S.hit(u, P + side * (sg * 2), 3.2, 3 * k, { knock = 6, stun = 0.2, fx = item.fx, bag = w })
			end
		end
		move(1, "h", 0, 0.3)
		move(2, "h", 0, 0.3)
		move(1, "off", 4.5, 0.3)
		move(2, "off", 4.5, 0.3)
		S.warn(P, 3.5, 0.6, c)
		S.seq({
			{ 0.6, function()
				nudge(1, "PERMESSO!")
				S.warn(P, 3.5, 0.55, c)
			end },
			{ 1.15, function()
				nudge(2, "SCUSI!")
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.45, function()
				move(1, "off", 6.5, 0.25)
				move(2, "off", 6.5, 0.25)
				S.show("label", P + UP * 8, { tx = "FATE LARGO!", c = c, size = 1 })
			end },
			{ 1.8, function()
				move(1, "off", 1.2, 0.1)
				move(2, "off", 1.2, 0.1)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "POP!", c = Color3.new(1, 1, 1), size = 1.4 })
				S.show("confetti", P + UP * 3, { c = c, n = 14 })
				S.fx("pop", { c = c, pos = P + UP * 2, r = 3 })
				S.hit(u, P, 3.5, 7 * k, { knock = 4, up = 24, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 2.3, function()
				move(1, "h", -5, 0.4)
				move(2, "h", -5, 0.4)
				move(1, "off", 4, 0.3)
				move(2, "off", 4, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.gomT or -10) < 3 then
				return
			end
			w.gomT = G.now()
			crowd(ps, item, w)
		end,
	}
end
