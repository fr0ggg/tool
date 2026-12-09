-- CAVALLINO COL BASTONE (stella O, move): galoppi sul cavallino di legno travolgendo chi sbarra la strada,
-- come sempre. Poi arriva il suo fratello gigante, il CAVALLINO SAPIENTE: si pianta sul bastone proprio
-- sopra il nemico e sopra la testa gli compare la domanda "2 + 1 = ?". Risponde battendo lo zoccolo di
-- ferro come i cavalli del circo: "UNO!", "DUE!", "TRE!" (ogni volta il cerchio a terra avvisa)... ma si
-- lascia prendere la mano e pesta il colpo in piu', fortissimo: "...E QUATTRO!". Poi s'inchina fiero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(120, 125, 135)
	local WHITE = Color3.fromRGB(245, 245, 240)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(190, 140, 80)
			local cM = item.colors[2] or Color3.fromRGB(110, 70, 40)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			local L = 3.8
			local spec = {
				{ "stick", Vector3.new(7, 0.5, 0.5), cW, "Cylinder" },
				{ "head", Vector3.new(1.4, 1.6, 2.6), cW },
				{ "snout", Vector3.new(1.3, 1.1, 1.2), cM },
				{ "earL", Vector3.new(0.3, 0.8, 0.4), cM, "Wedge" },
				{ "earR", Vector3.new(0.3, 0.8, 0.4), cM, "Wedge" },
				{ "mane", Vector3.new(0.5, 0.6, 2.4), cM },
				{ "eyeL", Vector3.new(0.35, 0.35, 0.35), WHITE, "Ball" },
				{ "eyeR", Vector3.new(0.35, 0.35, 0.35), WHITE, "Ball" },
				{ "shoe", Vector3.new(0.3, 1.6, 1.6), IRON, "Cylinder" },
			}
			local p = {}
			for i = 1, #spec do
				local s = spec[i]
				p[s[1]] = S.part({ size = s[2], color = s[3], shape = s[4], mat = (s[1] == "shoe") and "Metal" or "Wood", transp = 1, life = L })
			end
			local st = { P = nil, d = nil, h = 0, bow = 0 }
			S.loop(function(dt, t)
				if not (p.stick.Parent and u.alive) then
					return false
				end
				if not st.P then
					return true
				end
				local base = S.face(st.P + UP * st.h, st.d)
				p.stick.CFrame = base * CFrame.new(0, 3.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				p.shoe.CFrame = base * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local hc = base * CFrame.new(0, 7.6, 0) * CFrame.Angles(-0.5 - st.bow + math.sin(t * 6) * 0.05, 0, 0)
				p.head.CFrame = hc * CFrame.new(0, 0, -0.6)
				p.snout.CFrame = hc * CFrame.new(0, -0.3, -2.2)
				p.earL.CFrame = hc * CFrame.new(-0.45, 1.1, 0.4)
				p.earR.CFrame = hc * CFrame.new(0.45, 1.1, 0.4)
				p.mane.CFrame = hc * CFrame.new(0, 0.9, 0.3)
				p.eyeL.CFrame = hc * CFrame.new(-0.72, 0.3, -1)
				p.eyeR.CFrame = hc * CFrame.new(0.72, 0.3, -1)
				return true
			end, L)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(P, G.pos(u))
				if d.Magnitude < 0.1 then
					d = -S.dir(u, ps.aim)
				end
				st.d = d
				st.P = P
				for _, part in pairs(p) do
					part.Transparency = 0
				end
				S.anim(0.25, function(a)
					st.h = 14 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 3 })
				end)
				S.show("label", P + UP * 12, { tx = "2 + 1 = ?", c = WHITE, size = 1.1 })
				S.warn(P, 3.2, 0.8, c)
			end, "cavallino arriva")
			-- le zoccolate: quando, testo, danno, spinta
			local taps = { { 1.0, "UNO!", 3, 2 }, { 1.55, "DUE!", 3, 2 }, { 2.1, "TRE!", 3, 2 }, { 2.85, "...E QUATTRO!", 8, 30 } }
			for i = 1, #taps do
				local tp = taps[i]
				G.after(tp[1] - 0.3, function()
					if st.P and u.alive then
						S.anim(0.3, function(a)
							st.h = (i == 4 and 5 or 2) * S.ease.out(a)
						end)
					end
				end, "cavallino su")
				G.after(tp[1], function()
					if not (st.P and u.alive) then
						return
					end
					local P = st.P
					S.anim(0.08, function(a)
						st.h = (i == 4 and 5 or 2) * (1 - a)
					end)
					S.show("label", P + UP * (5 + i * 0.6), { tx = tp[2], c = (i == 4) and c or WHITE, size = (i == 4) and 1.4 or 0.9 })
					S.hit(u, P, 3.2, tp[3] * k, { knock = tp[4], up = (i == 4) and 12 or nil, stun = (i < 4) and 0.3 or nil, fx = item.fx, bag = bag })
					S.fx((i == 4) and "quake" or "thud", { pos = P, r = (i == 4) and 4 or 2.5 })
					if i < 3 then
						S.warn(P, 3.2, 0.55, c)
					elseif i == 3 then
						S.warn(P, 3.6, 0.75, Color3.fromRGB(255, 70, 50))
						S.say(P + UP * 10, "ANCORA UNO!", cM, 0.6)
					else
						S.shake(P, 0.8)
					end
				end, "cavallino zoccolo")
			end
			G.after(3.1, function()
				if st.P then
					S.say(p.head, "IIIH! GIUSTO?", cW, 0.6)
					S.anim(0.3, function(a)
						st.bow = 0.6 * a
					end)
				end
			end, "cavallino inchino")
			G.after(3.4, function()
				for _, part in pairs(p) do
					if part.Parent then
						S.fade(part, 0.3)
					end
				end
			end, "cavallino via")
		end,
	}
end
