-- ELETTRODO (stella O, melee): le pinzette che danno la scossa restano. Al primo colpo e poi ogni quattro
-- dietro di te spunta una PILA gigante e le due pinze a coccodrillo, la rossa e la nera, corrono verso il
-- nemico come due coccodrillini che mordono l'aria, "CRIC-CROC!", trascinandosi dietro i cavi. Lo mordono
-- ai due lati, "PRESO!" (il cerchio e' l'avviso), la pila si carica... "BZZZT!": la scintilla corre nei cavi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local COPPER = Color3.fromRGB(215, 130, 70)

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(len, 0.25, 0.25)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function zap(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.pinzeT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 220, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.7
		local B = S.ground(G.pos(u)) - d * 3 + UP * 1.6
		local cell = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.2, 2.2), color = cB, life = L, cf = CFrame.new(B) * CFrame.Angles(0, 0, math.pi / 2) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.9, 0.9), color = COPPER, mat = "Metal", life = L, cf = CFrame.new(B + UP * 1.8) * CFrame.Angles(0, 0, math.pi / 2) })
		local clips = {}
		for i = 1, 2 do
			local col = i == 1 and cR or cB
			local sgn = i == 1 and 1 or -1
			clips[i] = {
				lo = S.part({ size = Vector3.new(1.1, 0.45, 2.6), color = col, life = L }),
				hi = S.part({ size = Vector3.new(1.1, 0.45, 2.6), color = col, life = L }),
				wire = S.part({ size = Vector3.new(1, 0.25, 0.25), color = col, life = L }),
				spark = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 1, life = L }),
				pos = G.pos(u) + side * sgn * 1.5,
				to = P + side * sgn * 2.4 + UP * 1.2,
				face = side * -sgn,
				sgn = sgn,
			}
		end
		local st = { chomp = true, open = 0 }
		S.loop(function(dt, t)
			if not cell.Parent then
				return false
			end
			for i = 1, 2 do
				local cl = clips[i]
				local ang = st.chomp and math.abs(math.sin(t * 18 + i)) * 0.7 or st.open
				local hinge = CFrame.lookAt(cl.pos, cl.pos + cl.face) * CFrame.new(0, 0, 1.3)
				cl.lo.CFrame = hinge * CFrame.new(0, -0.25, -1.3)
				cl.hi.CFrame = hinge * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0.25, -1.3)
				bar(cl.wire, B + UP * 1.8, (hinge * CFrame.new(0, 0, 0.2)).Position)
			end
			return u.alive
		end, L)
		S.say(cap, "CRIC-CROC!", cR, 0.7)
		for i = 1, 2 do
			local cl = clips[i]
			local from = cl.pos
			S.anim(0.7, function(a)
				cl.pos = from:Lerp(cl.to, S.ease.out(a)) + UP * math.abs(math.sin(a * 9)) * 0.8
				cl.face = G.flatDir(cl.pos, P + side * cl.sgn * 0.2)
			end)
		end
		G.after(0.72, function()
			st.chomp = false
			st.open = 0
			S.say(P + UP * 7, "PRESO!", cR, 0.7)
			S.warn(P, 3.5, 0.75, c)
			S.show("meter", cell, { tx = "CARICA", c = c, dur = 0.7 })
		end, "elettrodo morso")
		G.after(1.45, function()
			for i = 1, 2 do
				local cl = clips[i]
				cl.spark.Transparency = 0
				local a0 = B + UP * 1.8
				S.anim(0.2, function(a)
					cl.spark.CFrame = CFrame.new(a0:Lerp(cl.pos, a))
				end)
			end
		end, "elettrodo scintilla")
		G.after(1.7, function()
			if not u.alive then
				return
			end
			S.fx("bolt", { c = c, from = clips[1].pos, to = clips[2].pos })
			S.show("label", P + UP * 6, { tx = "BZZZT!", c = c, size = 1.3 })
			S.show("sparkle", P + UP * 2, { c = c, n = 10 })
			S.hit(u, P, 3.5, 9 * k, { knock = 10, up = 6, stun = 1, fx = item.fx, bag = bag })
			st.open = 0.8
			for i = 1, 2 do
				clips[i].spark.Transparency = 1
			end
		end, "elettrodo scossa")
		G.after(2.05, function()
			S.say(cap, "SCARICA...", cB, 0.6)
			for i = 1, 2 do
				local cl = clips[i]
				local from = cl.pos
				S.anim(0.4, function(a)
					cl.pos = from:Lerp(B, a) + UP * math.sin(a * math.pi) * 3
				end, function()
					S.fade(cl.lo, 0.2)
					S.fade(cl.hi, 0.2)
					S.fade(cl.wire, 0.2)
				end)
			end
			S.fade(cell, 0.5)
			S.fade(cap, 0.5)
		end, "elettrodo via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pinzeT or 0) then
				return
			end
			zap(ps, item, w)
		end,
	}
end
