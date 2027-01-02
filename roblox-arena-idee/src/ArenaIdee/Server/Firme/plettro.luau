-- PLETTRO (stella P, throw): il plettro lanciato come una stellina resta. In piu' sopra il nemico compare
-- una CHITARRA gigante a pancia in giu': "IL PLETTRO E' CADUTO DENTRO!". La chitarra si scuote tutta per
-- farlo uscire dal buco, "TIC! TIC! TIC!" (il cerchio e' l'avviso), finche' "PLINK!": il plettro casca giu'
-- dritto in testa al nemico. "TROVATO!"... ma la chitarra scivola: "OPS!" e gli piomba addosso di pancia,
-- "BWOMMM!", con le corde che vibrano per un bel po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(210, 150, 80)
	local DARK = Color3.fromRGB(70, 40, 25)
	local STRING = Color3.fromRGB(235, 230, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(220, 40, 50)
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, cP)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local function cyl(dia, th, col, mat)
					return S.part({ shape = "Cylinder", size = Vector3.new(th, dia, dia), color = col, mat = mat or "Wood", life = L })
				end
				local low = cyl(7, 1.6, cW)
				local upp = cyl(5.4, 1.6, cW)
				local hole = cyl(1.9, 0.2, DARK, "SmoothPlastic")
				local neck = S.part({ size = Vector3.new(1, 0.5, 7), color = DARK, mat = "Wood", life = L })
				local head = S.part({ size = Vector3.new(1.5, 0.5, 2), color = DARK, mat = "Wood", life = L })
				local strs = {}
				for i = 1, 3 do
					strs[i] = S.part({ size = Vector3.new(0.08, 0.08, 11), color = STRING, mat = "Metal", life = L })
				end
				local pick = S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.8, 1.6), color = cP, life = L })
				-- st.c = centro della pancia; flip = pi a pancia in giu', 0 dritta; vib = corde che vibrano
				local st = { c = P + UP * 10, flip = math.pi, shake = 0, vib = 0, pickFree = false }
				S.loop(function(dt, t)
					if not low.Parent then
						return false
					end
					local F = CFrame.lookAt(st.c, st.c + d) * CFrame.Angles(math.sin(t * 31) * st.shake * 0.25, 0, st.flip + math.cos(t * 27) * st.shake * 0.3)
					local vert = CFrame.Angles(0, 0, math.pi / 2)
					low.CFrame = F * CFrame.new(0, 0, 2) * vert
					upp.CFrame = F * CFrame.new(0, 0, -2.4) * vert
					hole.CFrame = F * CFrame.new(0, 0.85, -0.6) * vert
					neck.CFrame = F * CFrame.new(0, 0.6, -7.5)
					head.CFrame = F * CFrame.new(0, 0.6, -12)
					for i = 1, 3 do
						local wob = math.sin(t * 60 + i) * st.vib * 0.25
						strs[i].CFrame = F * CFrame.new((i - 2) * 0.3 + wob, 1.0, -5)
					end
					if not st.pickFree then
						pick.CFrame = F * CFrame.new(0, 0.2, -0.6) * CFrame.Angles(0, math.pi / 2, 0)
					end
					return S.alive(rec)
				end, L)
				S.fx("poof", { c = cW, pos = st.c, r = 4 })
				S.say(P + UP * 15, "IL PLETTRO E' CADUTO DENTRO!", cP, 1.1)
				st.shake = 1
				for i = 1, 3 do
					G.after(0.35 + i * 0.3, function()
						S.show("label", st.c + UP * 3, { tx = "TIC!", c = cP, size = 0.8 })
					end, "plettro tic")
				end
				S.warn(P, 4, 1.1, c)
				S.seq({
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						st.pickFree = true
						local from = pick.Position
						S.anim(0.18, function(a)
							pick.CFrame = CFrame.new(from:Lerp(P + UP * 4, a * a)) * CFrame.Angles(a * 9, 0, a * 5)
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 7, { tx = "PLINK!", c = cP, size = 1.2 })
							S.hit(u, P, 4, 6 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = rec })
							S.fly(pick, P + UP * 4, P + d * 5 + UP * 0.3, 0.5, 3, nil, 2)
							S.say(P + UP * 12, "TROVATO!", cP, 0.6)
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 13, "OPS!", cW, 0.6)
						S.warn(P, 5, 0.65, c)
						st.shake = 0.5
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						local c0 = st.c
						S.anim(0.2, function(a)
							st.c = c0:Lerp(P + UP * 1.3, a * a)
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 8, { tx = "BWOMMM!", c = cW, size = 1.4 })
							S.show("ring", P + UP * 1, { c = cW, n = 2 })
							S.fx("thud", { pos = P, r = 5 })
							S.hit(u, P, 5, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
							st.vib = 1
							S.anim(1, function(a)
								st.vib = 1 - a
							end)
						end)
					end },
					{ 3.5, function()
						local all = { low, upp, hole, neck, head, pick, strs[1], strs[2], strs[3] }
						for i = 1, #all do
							S.fade(all[i], 0.35)
						end
					end },
				})
			end, "plettro")
		end,
	}
end
