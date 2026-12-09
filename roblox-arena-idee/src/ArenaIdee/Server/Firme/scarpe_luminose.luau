-- SCARPE LUMINOSE (stella Q, move): lo scatto lampeggiante che abbaglia resta. Quando ti fermi i talloni
-- si accendono uno alla volta, ROSSO, VERDE e BLU, e da ciascuno parte una lucina che corre per terra
-- in curva verso il nemico. Le tre lucine arrivano da tre lati sul cerchio d'avviso e si fondono:
-- rosso + verde + blu fa... "BIANCO!", un lampo bianchissimo che abbaglia chi c'e' in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local RGB = { Color3.fromRGB(255, 50, 50), Color3.fromRGB(60, 255, 90), Color3.fromRGB(60, 120, 255) }
	local NAMES = { "ROSSO!", "VERDE!", "BLU!" }

	local function bez(a, b, c, t)
		local m = 1 - t
		return a * (m * m) + b * (2 * m * t) + c * (t * t)
	end

	local function lights(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.2
		local dots, from, ctrl = {}, {}, {}
		local dist = (P - O).Magnitude
		for i = 1, 3 do
			local s = i - 2
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = RGB[i], neon = true, transp = 1, life = L })
			from[i] = O + side * (s * 1.2) + UP * 0.7
			ctrl[i] = O:Lerp(P, 0.5) + side * (s * dist * 0.45) + UP * (s == 0 and 4 or 0.7)
		end
		local st = { t = {} }
		S.loop(function()
			if not dots[1].Parent then
				return false
			end
			for i = 1, 3 do
				local a = st.t[i]
				if a then
					dots[i].CFrame = CFrame.new(bez(from[i], ctrl[i], P + UP * 0.7, a))
				else
					dots[i].CFrame = CFrame.new(from[i])
				end
			end
			return true
		end, L)
		S.warn(P, 4.5, 1.2, WHITE)
		for i = 1, 3 do
			G.after(0.15 * (i - 1), function()
				if not u.alive then
					return
				end
				dots[i].Transparency = 0
				S.say(from[i] + UP * 2.5, NAMES[i], RGB[i], 0.5)
				S.anim(0.9 - 0.15 * (i - 1) + 0.1, function(a)
					st.t[i] = S.ease.inOut(a)
				end)
			end, "scarpe_luminose luce")
		end
		G.after(1.2, function()
			for i = 1, 3 do
				S.fade(dots[i], 0.15)
			end
			if not u.alive then
				return
			end
			S.flash(P + UP * 2, WHITE, 9)
			S.show("label", P + UP * 6, { tx = "BIANCO!", c = WHITE, size = 1.4 })
			S.show("ring", P + UP * 0.5, { c = RGB[1], c2 = RGB[3], r = 4.5, n = 3 })
			S.show("sparkle", P + UP * 2, { c = WHITE, n = 10 })
			local n, list = S.hit(u, P, 4.5, 9 * k, { knock = 10, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.6)
			end
			S.show("rainbow", P + UP * 3, { r = 5, dur = 1 })
		end, "scarpe_luminose bianco")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- aspetta la fine dello scatto
			G.after(0.5, function()
				lights(ps, item)
			end, "scarpe_luminose")
		end,
	}
end
