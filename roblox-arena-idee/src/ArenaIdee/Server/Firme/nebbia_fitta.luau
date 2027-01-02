-- NEBBIA FITTA (stella M, aura): la nebbia che confonde i nemici resta. In piu' e' cosi' fitta che si taglia:
-- attorno al nemico si stringe un CUBO di nebbia solida ("CHE NEBBIONE!") e dall'alto cala un gigantesco
-- AFFETTAUOVA coi fili tesi, che suonano come un'arpa: "TING! TING!" (il cerchio e' l'avviso). "ZAC!": il cubo
-- e' tagliato a fette, chi c'e' dentro resta stordito e confuso, poi le fette si aprono a ventaglio e gli
-- crollano addosso: "FLOP FLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOG = Color3.fromRGB(215, 220, 228)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local XS = { -2.8, -1.4, 0, 1.4, 2.8 }
	local WX = { -2.1, -0.7, 0.7, 2.1 }

	local function slicer(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FOG
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(250, 250, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local base = CFrame.lookAt(P + UP * 3.5, P + UP * 3.5 + d)
		local L = 3
		local slabs, wires = {}, {}
		for i = 1, 5 do
			slabs[i] = S.part({ size = Vector3.new(1.4, 7, 7), color = cF, transp = 0.25, life = L, cf = base * CFrame.new(XS[i], 0, 0) })
		end
		for i = 1, 4 do
			wires[i] = S.part({ size = Vector3.new(0.12, 0.12, 8.4), color = c, neon = true, life = L })
		end
		local bars = {
			S.part({ size = Vector3.new(7.4, 0.35, 0.35), color = STEEL, mat = "Metal", life = L }),
			S.part({ size = Vector3.new(7.4, 0.35, 0.35), color = STEEL, mat = "Metal", life = L }),
		}
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.6, 0.6), color = Color3.fromRGB(240, 120, 90), life = L })
		local st = { y = 12, gap = 0, tilt = 0 }
		S.loop(function()
			if not slabs[1].Parent then
				return false
			end
			for i = 1, 5 do
				local x = XS[i] * (1 + st.gap)
				local s = (x > 0.1) and 1 or ((x < -0.1) and -1 or 0)
				if s == 0 then
					slabs[i].CFrame = base * CFrame.new(0, -3.5 * st.tilt, 0) * CFrame.Angles(st.tilt * 1.2, 0, 0)
				else
					slabs[i].CFrame = base * CFrame.new(x + s * 0.7, -3.5, 0) * CFrame.Angles(0, 0, -s * st.tilt * 1.45) * CFrame.new(-s * 0.7, 3.5, 0)
				end
			end
			for i = 1, 4 do
				wires[i].CFrame = base * CFrame.new(WX[i], st.y, 0)
			end
			bars[1].CFrame = base * CFrame.new(0, st.y, 4.1)
			bars[2].CFrame = base * CFrame.new(0, st.y, -4.1)
			grip.CFrame = base * CFrame.new(0, st.y + 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(P + UP * 9, "CHE NEBBIONE!", cF, 0.8)
		S.show("smoke", P + UP * 2, { c = cF, n = 8, r = 4 })
		S.warn(P, 4.2, 1.0, c)
		S.seq({
			{ 0.3, function()
				S.anim(0.75, function(a)
					st.y = 12 - 15.2 * a * a
				end)
			end },
			{ 0.45, function()
				S.say(wires[1], "TING!", c, 0.4)
			end },
			{ 0.7, function()
				S.say(wires[4], "TING! TING!", c, 0.4)
				S.show("glyphs", P + UP * 6, { tx = "~", c = c, n = 5 })
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "ZAC!", c = c, size = 1.3 })
				local _, list = S.hit(u, P, 4.2, 6 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6)
				end
				S.anim(0.25, function(a)
					st.gap = 0.25 * a
				end)
				S.warn(P, 6, 0.75, cF)
			end },
			{ 1.35, function()
				S.anim(0.45, function(a)
					st.tilt = S.ease.bounce(a)
					st.y = -3.2 + 6 * a
				end)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FLOP FLOP!", c = cF, size = 1.1 })
				S.shake(P, 0.5)
				S.hit(u, P, 6, 5 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
				S.show("smoke", P + UP, { c = cF, n = 10, r = 6 })
			end },
			{ 2.3, function()
				for i = 1, 5 do
					S.fade(slabs[i], 0.6)
				end
				for i = 1, 4 do
					S.fade(wires[i], 0.4)
				end
				S.fade(bars[1], 0.4)
				S.fade(bars[2], 0.4)
				S.fade(grip, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				slicer(ps, item)
			end, "nebbia_fitta")
		end,
	}
end
