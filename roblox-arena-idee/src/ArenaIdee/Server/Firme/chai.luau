-- CHAI (stella T, buff): il te' speziato e tiepido che ti rimette in forze piano piano resta. In piu' sotto
-- il nemico compare il PENTOLINO del chai, col latte e il te' che sobbollono piano e le spezie a galla
-- (cannella, cardamomo, zenzero). Il latte comincia a salire, "SALE... SALE...", e la schiuma color crema
-- si gonfia come un cupolone che lo solleva (il cerchio e' l'avviso). Nessuno spegne in tempo: "TRABOCCA!",
-- la schiuma tiepida scappa dal bordo tutta intorno in un'onda soffice che spinge via chi c'e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POT = Color3.fromRGB(90, 90, 100)
	local TEA = Color3.fromRGB(190, 125, 70)
	local FOAM = Color3.fromRGB(250, 235, 205)
	local SPICES = {
		{ Color3.fromRGB(140, 80, 40), Vector3.new(2.2, 0.35, 0.35) },
		{ Color3.fromRGB(120, 160, 70), Vector3.new(0.6, 0.6, 0.6) },
		{ Color3.fromRGB(225, 175, 90), Vector3.new(0.9, 0.6, 0.7) },
	}
	local NR = 6

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or TEA
		local cF = item.colors[2] or FOAM
		local c = G.fxColor(item.fx, cT)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local up = CFrame.Angles(0, 0, math.pi / 2)
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 7, 7), color = POT, mat = "Metal", life = L, cf = CFrame.new(P + UP * 1.1) * up })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7.4, 7.4), color = Color3.fromRGB(60, 60, 70), mat = "Metal", life = L, cf = CFrame.new(P + UP * 2.25) * up })
		local tea = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 6.4, 6.4), color = cT, life = L, cf = CFrame.new(P + UP * 2.3) * up })
		local foam = S.part({ shape = "Ball", size = Vector3.new(6.2, 0.4, 6.2), color = cF, life = L })
		local sp = {}
		for i = 1, 3 do
			sp[i] = S.part({ size = SPICES[i][2], color = SPICES[i][1], shape = (i == 2) and "Ball" or nil, life = L })
		end
		local ring = {}
		for i = 1, NR do
			ring[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 2.4), color = cF, transp = 1, life = L })
		end
		-- h = altezza della schiuma, ov = quanto e' traboccata (0..1)
		local st = { h = 0.4, ov = 0 }
		S.loop(function(dt, tt)
			if not foam.Parent then
				return false
			end
			local h = st.h * (1 + math.sin(tt * 9) * 0.04)
			foam.Size = Vector3.new(6.2 + st.ov * 1.5, h, 6.2 + st.ov * 1.5)
			foam.CFrame = CFrame.new(P + UP * (2.3 + h * 0.25))
			for i = 1, 3 do
				local an = tt * 1.2 + i * 2.1
				local p = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 1.5 + UP * (2.4 + h * 0.5)
				sp[i].CFrame = CFrame.new(p) * CFrame.Angles(0, an * 2, math.sin(tt * 4 + i) * 0.4)
			end
			if st.ov > 0 then
				for i = 1, NR do
					local an = i * math.pi * 2 / NR
					local r = 3.6 + 4.5 * st.ov
					local s = 2.4 * (1 - st.ov * 0.5)
					ring[i].Size = Vector3.new(s, s * 0.65, s)
					ring[i].CFrame = CFrame.new(P + Vector3.new(math.cos(an), 0, math.sin(an)) * r + UP * (2.2 * (1 - st.ov) + 0.6))
				end
			end
			return u.alive
		end, L)
		S.show("smoke", P + UP * 3, { c = Color3.fromRGB(245, 240, 230), n = 4 })
		S.say(P + UP * 5, "SALE... SALE...", cT, 1.1)
		S.warn(P, 3.6, 1.1, c)
		S.anim(1.1, function(a)
			st.h = 0.4 + 6.6 * a * a
		end)
		S.seq({
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "BLUB!", c = cF, size = 1 })
				S.hit(u, P, 3.6, 6 * k, { knock = 4, up = 14, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(P, 8, 0.85, c)
			end },
			{ 1.6, function()
				S.say(foam, "ATTENTO!", cT, 0.5)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TRABOCCA!", c = cT, size = 1.4 })
				for i = 1, NR do
					ring[i].Transparency = 0
				end
				S.anim(0.45, function(a)
					st.ov = S.ease.out(a)
					st.h = 7 - 5.5 * a
				end)
				S.hit(u, P, 8, 7 * k, { knock = 26, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.fade(pot, 0.3)
				S.fade(rim, 0.3)
				S.fade(tea, 0.3)
				S.fade(foam, 0.3)
				for i = 1, 3 do
					S.fade(sp[i], 0.3)
				end
				for i = 1, NR do
					S.fade(ring[i], 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "chai")
		end,
	}
end
