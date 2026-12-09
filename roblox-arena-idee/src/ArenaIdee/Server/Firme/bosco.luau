-- BOSCO (stella T, strike): la foresta che spunta di colpo sotto i nemici resta. In piu' il SOTTOBOSCO si
-- sveglia attorno al nemico: cinque felci giovani spuntano da terra arrotolate a ricciolo, come pastorali di
-- velluto verde, "SSST... IL BOSCO SI SVEGLIA" (il cerchio e' l'avviso). Piano piano si srotolano, "FRUSC...",
-- solleticandolo, finche' sono belle dritte... poi scattano tutte insieme verso il centro come fruste di
-- foglie, "FLIK!", e lo lanciano in aria in una pioggia di foglioline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FERN = Color3.fromRGB(70, 160, 70)
	local TIP = Color3.fromRGB(150, 210, 90)
	local N = 5
	local SEG = 4
	local LEN = 1.5
	local RAD = 3.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or FERN
			local cT = item.colors[3] or TIP
			local c = G.fxColor(item.fx, cF)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.4
				local fronds = {}
				for i = 1, N do
					local a = i * 2 * math.pi / N
					local o = Vector3.new(math.cos(a), 0, math.sin(a))
					local f = { base = P + o * RAD, inw = -o, side = Vector3.new(-o.Z, 0, o.X), seg = {} }
					for j = 1, SEG do
						f.seg[j] = S.part({ size = Vector3.new(1.3 - j * 0.2, LEN, 0.15), color = (j == SEG) and cT or cF, mat = "Grass", life = L })
					end
					fronds[i] = f
				end
				-- bend = piega per giunto (negativo = ricciolo verso fuori, positivo = frusta verso il nemico)
				local st = { bend = -1.1, grow = 0 }
				S.loop(function(dt, t)
					if not fronds[1].seg[1].Parent then
						return false
					end
					for i = 1, N do
						local f = fronds[i]
						local p = f.base - UP * (1 - st.grow) * 3
						local ang = 0.15 + math.sin(t * 4 + i) * 0.04
						for j = 1, SEG do
							ang = ang + st.bend * (0.6 + j * 0.25)
							local dv = UP * math.cos(ang) + f.inw * math.sin(ang)
							local ctr = p + dv * (LEN / 2)
							f.seg[j].CFrame = CFrame.fromMatrix(ctr, f.side, dv)
							p = p + dv * LEN
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.grow = S.ease.out(a)
				end)
				S.fx("uproot", { pos = P, r = 4 })
				S.say(P + UP * 7, "SSST... IL BOSCO SI SVEGLIA", cT, 0.8)
				S.warn(P, 4, 1.0, c)
				S.anim(1.3, function(a)
					st.bend = -1.1 * (1 - a) * (1 - a)
				end)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FRUSC...", c = cF, size = 0.8 })
						S.hit(u, P, 4, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					end },
					{ 1.1, function()
						S.warn(P, 4.5, 0.7, c)
					end },
					{ 1.6, function()
						S.anim(0.12, function(a)
							st.bend = 0.42 * a
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "FLIK!", c = cT, size = 1.3 })
						S.show("props", P + UP * 3, { mode = "wedge", c = cF, c2 = cT, n = 12, size = 0.4 })
						S.fx("pulse", { c = c, pos = P, r = 4.5 })
						S.hit(u, P, 4.5, 10 * k, { knock = 6, up = 26, fx = item.fx, bag = rec })
					end },
					{ 2.1, function()
						S.anim(0.5, function(a)
							st.bend = 0.42 * (1 - a)
						end)
					end },
					{ 2.8, function()
						S.anim(0.4, function(a)
							st.grow = 1 - a
						end)
						for i = 1, N do
							for j = 1, SEG do
								S.fade(fronds[i].seg[j], 0.4)
							end
						end
					end },
				})
			end, "bosco")
		end,
	}
end
