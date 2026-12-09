-- FORMINE (stella P, build): il muretto di stelline e conchiglie di sabbia resta. In piu' tre formine giganti
-- di plastica, una STELLA, una CONCHIGLIA e un PESCIOLINO, arrivano saltellando in fila fino al nemico e gli
-- piombano addosso a bocca in giu' una dopo l'altra (il cerchio e' l'avviso): "STELLA!", "CONCHIGLIA!",
-- "PESCIOLINO!". Ogni formina si rialza e lascia una figura di sabbia perfetta. Alla fine: "CRUMBLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 135)

	-- forme fatte di pezzi: { dimensione, spostamento, rotazione y, forma }
	local SHAPES = {
		{ name = "STELLA!", parts = {} },
		{ name = "CONCHIGLIA!", parts = {
			{ Vector3.new(4.2, 1.4, 3.6), Vector3.new(0, 0, 0), 0, "Ball" },
			{ Vector3.new(0.4, 1.6, 3.4), Vector3.new(-1, 0.1, 0), 0.25 },
			{ Vector3.new(0.4, 1.6, 3.4), Vector3.new(1, 0.1, 0), -0.25 },
		} },
		{ name = "PESCIOLINO!", parts = {
			{ Vector3.new(2.6, 1.4, 4.4), Vector3.new(0, 0, 0), 0, "Ball" },
			{ Vector3.new(2.4, 1.2, 1.6), Vector3.new(0, 0, 2.6), 0 },
		} },
	}
	for i = 0, 4 do
		local a = i * 2 * math.pi / 5
		table.insert(SHAPES[1].parts, { Vector3.new(1.1, 1.2, 2.4), Vector3.new(math.sin(a) * 1.3, 0, math.cos(a) * 1.3), a })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[2] or Color3.fromRGB(255, 140, 40), Color3.fromRGB(60, 150, 240), Color3.fromRGB(80, 200, 110) }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u) + dir * 3)
				local L = 4.2
				local fd = G.flatDir(O, P)
				if fd.Magnitude < 0.1 then
					fd = dir
				end
				for j = 1, 3 do
					local sh = SHAPES[j]
					local mold = {}
					for q = 1, #sh.parts do
						local d = sh.parts[q]
						mold[q] = S.part({ size = d[1], shape = d[4], color = cols[j], life = L })
					end
					-- in fila una dietro l'altra, in attesa del proprio turno
					local O2 = O - fd * (j - 1) * 4.5
					local st = { at = O2, h = 0 }
					local function place(list, pos, h)
						for q = 1, #list do
							local d = sh.parts[q]
							if list[q].Parent then
								list[q].CFrame = CFrame.new(pos + UP * (h + 0.7) + d[2]) * CFrame.Angles(0, d[3], 0)
							end
						end
					end
					place(mold, O2, 0)
					local t0 = 0.15 + (j - 1) * 0.75
					local hit = t0 + 0.75
					-- arrivo a saltelli fino a sopra il nemico
					G.after(t0, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 4, 0.7, c)
						S.say(O2 + UP * 3, sh.name, cols[j], 0.6)
						S.anim(0.6, function(a)
							st.at = O2:Lerp(P, a)
							st.h = math.abs(math.sin(a * math.pi * 3)) * 2.5 + a * 6
							place(mold, st.at, st.h)
						end)
					end, "formine salti")
					G.after(hit - 0.1, function()
						S.anim(0.1, function(a)
							place(mold, P, 6 * (1 - a))
						end)
					end, "formine giu'")
					G.after(hit, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (6 + j), { tx = sh.name, c = cols[j], size = 1 + j * 0.15 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 4, (j == 3 and 7 or 4) * k, { knock = (j == 3) and 16 or 0, up = (j == 3) and 12 or nil, stun = (j < 3) and 0.4 or nil, fx = item.fx, bag = rec })
						-- la figura di sabbia resta, la formina si rialza e se ne va
						local cast = {}
						for q = 1, #sh.parts do
							local d = sh.parts[q]
							cast[q] = S.part({ size = d[1], shape = d[4], color = SAND, mat = "Sand", life = L - hit })
						end
						local off = Vector3.new(j - 2, 0, (j - 2) * 0.6) * 2.4
						place(cast, P + off, -0.1)
						S.anim(0.4, function(a)
							place(mold, P + off, 5 * S.ease.out(a))
						end, function()
							for q = 1, #mold do
								S.fade(mold[q], 0.25)
							end
						end)
						if j == 3 then
							G.after(0.9, function()
								S.show("label", P + UP * 5, { tx = "CRUMBLE!", c = SAND, size = 1 })
								S.show("props", P + UP, { c = SAND, n = 10, mode = "cube" })
								for q = 1, #cast do
									S.fade(cast[q], 0.4)
								end
							end, "formine crollo")
						end
					end, "formine colpo")
				end
			end, "formine")
		end,
	}
end
