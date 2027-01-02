-- CASCO SPAZIALE (stella L, buff): l'aria pulita del casco ti toglie gli stati brutti, come sempre. In piu'
-- ai lati del casco si accendono due faretti: "CLIC! CLIC!". I due coni di luce partono dai lati del nemico
-- e scivolano per terra uno verso l'altro come in una ricerca al buio (il cerchio d'avviso e' dove si
-- incrociano). Quando si incontrano su di lui: "TROVATO!", un lampo bianco lo abbaglia e lo spinge via.
-- Poi il vetro del casco si appanna di brillantini: "ARIA PULITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 250, 200)
	local GLASS = Color3.fromRGB(180, 230, 255)

	local function lamps(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = G.fxColor(item.fx, LIGHT)
		local cG = item.colors[2] or GLASS
		local head = u.model and u.model:FindFirstChild("Head")
		local function headCF()
			if head and head.Parent then
				return head.CFrame
			end
			return u.root.CFrame * CFrame.new(0, 1.6, 0)
		end
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local beams = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			beams[i] = {
				s = s,
				lamp = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = cL, neon = true, life = 2.6 }),
				ray = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cL, neon = true, transp = 0.55, life = 2.6, shadow = false }),
				spot = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.4, 3.4), color = cL, neon = true, transp = 0.35, life = 2.6, shadow = false }),
				T = P + side * (8 * s),
			}
		end
		local st = { on = false, w = 0.35 }
		S.loop(function(dt, t)
			if not (beams[1].lamp.Parent and u.alive) then
				return false
			end
			local hc = headCF()
			for i = 1, 2 do
				local b = beams[i]
				local L = (hc * CFrame.new(0.85 * b.s, 0.2, -0.2)).Position
				b.lamp.CFrame = CFrame.new(L)
				if st.on then
					local T = b.T + UP * 0.1
					local len = (T - L).Magnitude
					b.ray.Size = Vector3.new(st.w, st.w, len)
					b.ray.CFrame = CFrame.lookAt((L + T) / 2, T)
					b.spot.CFrame = CFrame.new(T) * CFrame.Angles(0, 0, math.pi / 2)
					b.ray.Transparency = 0.55
					b.spot.Transparency = 0.35 + math.sin(t * 20) * 0.1
				else
					b.ray.Transparency = 1
					b.spot.Transparency = 1
				end
			end
			return true
		end, 2.6)
		S.say(u.model, "CLIC! CLIC!", cG, 0.6)
		S.show("holo", u.model, { tx = "RICERCA...", c = cG, dur = 1.2 })
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				st.on = true
				S.warn(P, 3.8, 1.0, cL)
				local a1, a2 = beams[1].T, beams[2].T
				S.anim(1.0, function(a)
					local x = S.ease.inOut(a)
					local wob = d * math.sin(a * 9) * 1.6 * (1 - a)
					beams[1].T = a1:Lerp(P, x) + wob
					beams[2].T = a2:Lerp(P, x) - wob
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				st.w = 1.1
				S.show("label", P + UP * 6, { tx = "TROVATO!", c = cL, size = 1.3 })
				S.show("flash", P, { c = Color3.new(1, 1, 1), r = 12 })
				S.fx("nova", { c = cL, pos = P + UP, r = 4 })
				local _, list = S.hit(u, P, 3.8, 9 * k, { knock = 20, up = 6, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "*", c = cL, n = 5 })
				end
			end },
			{ 1.8, function()
				st.on = false
				for i = 1, 2 do
					S.fade(beams[i].lamp, 0.4)
				end
				if u.alive then
					S.show("sparkle", u.model, { c = cG, n = 10 })
					S.say(u.model, "ARIA PULITA!", cG, 0.8)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				lamps(ps, item)
			end, "casco spaziale")
		end,
	}
end
