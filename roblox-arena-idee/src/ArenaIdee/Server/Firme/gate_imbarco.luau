-- GATE D'IMBARCO (stella P, build): il gate chiuso che non fa passare nessuno resta. In piu' attorno al
-- nemico spuntano da terra quattro PALETTI coi nastri estensibili della fila: "PREGO, IN FILA!". I nastri
-- blu corrono da un paletto all'altro e lo chiudono in un quadrato (l'avviso), poi "ZAC!" si riavvolgono
-- di colpo e lo strattonano, stordito. Per finire i nastri si agganciano tutti sotto di lui come un'amaca
-- e i paletti si allungano come cannocchiali: "SALA VIP: PIANO DI SOPRA!", lo issano in alto... e i
-- quattro ganci si sganciano insieme, "CLIC!": giu' di sotto, "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(195, 200, 210)
	local BLUE = Color3.fromRGB(40, 80, 200)
	local GOLD = Color3.fromRGB(240, 200, 80)

	-- nastro tra due punti (sparisce se troppo corto)
	local function belt(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.1 then
			p.Transparency = 1
			return
		end
		p.Transparency = 0
		p.Size = Vector3.new(0.15, 0.7, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STEEL
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cB)
			local L = 4.2
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local corner = { P - d * 4 - side * 4, P - d * 4 + side * 4, P + d * 4 + side * 4, P + d * 4 - side * 4 }
				local posts, tops, belts = {}, {}, {}
				for i = 1, 4 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 0.5, 0.5), color = cS, mat = "Metal", life = L })
					tops[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cB, life = L })
					belts[i] = S.part({ size = Vector3.new(0.15, 0.7, 1), color = cB, mat = "Fabric", transp = 1, life = L })
				end
				-- y = paletti che salgono da terra, h = altezza dei paletti (cannocchiale), len = nastri in quadrato,
				-- sling = nastri agganciati al centro (amaca), cy = altezza dell'amaca
				local st = { y = -4, h = 3.6, len = 0, sling = false, cy = 0.6 }
				S.loop(function(dt, t)
					if not (posts[1].Parent and S.alive(rec)) then
						return false
					end
					local mid = P + UP * st.cy
					for i = 1, 4 do
						local b = corner[i] + UP * st.y
						posts[i].Size = Vector3.new(st.h, 0.5, 0.5)
						posts[i].CFrame = CFrame.new(b + UP * (st.h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						tops[i].CFrame = CFrame.new(b + UP * (st.h + 0.1))
						local a = b + UP * (st.h - 0.6)
						if st.sling then
							belt(belts[i], a, mid)
						else
							local nx = corner[i % 4 + 1] + UP * (st.y + st.h - 0.6)
							belt(belts[i], a, a:Lerp(nx, st.len))
						end
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.y = -4 + 4 * S.ease.back(a)
				end)
				S.fx("build", { c = cB, pos = P, r = 4 })
				S.say(P + UP * 8, "PREGO, IN FILA!", cB, 0.9)
				S.seq({
					{ 0.35, function()
						S.anim(0.5, function(a)
							st.len = a
						end)
						S.warn(P, 4, 1.0, c)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.len = 1 - a
						end)
						S.show("label", P + UP * 6, { tx = "ZAC!", c = cB, size = 1.2 })
						S.shake(P, 0.5)
						S.hit(u, P, 4.2, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- i quattro nastri si agganciano tutti al centro, sotto i suoi piedi
						st.sling = true
						st.cy = 0.6
						S.show("label", P + UP * 7, { tx = "SALA VIP: PIANO DI SOPRA!", c = GOLD, size = 1 })
						S.warn(P, 4, 1.0, GOLD)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- i paletti si allungano come cannocchiali e l'amaca lo issa
						S.anim(0.45, function(a)
							local e2 = S.ease.out(a)
							st.h = 3.6 + 6 * e2
							st.cy = 0.6 + 6 * e2
						end)
						S.show("label", P + UP * 5, { tx = "CLIC-CLIC-CLIC!", c = cS, size = 0.8 })
						S.hit(u, P, 4, 4 * k, { knock = 0, up = 24, stun = 0.5, fx = item.fx, bag = rec })
						S.warn(P, 3.6, 0.95, Color3.fromRGB(255, 70, 50))
					end },
					{ 3.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- i ganci si sganciano insieme: i nastri tornano ai paletti
						st.sling = false
						st.len = 0
						S.show("label", P + UP * 11, { tx = "CLIC!", c = cB, size = 1.1 })
						S.say(P + UP * 9, "...OPS!", Color3.new(1, 1, 1), 0.5)
					end },
					{ 3.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUMP!", c = c, size = 1.4 })
						S.fx("thud", { pos = P, r = 4 })
						S.show("ring", P, { c = cB, r = 5 })
						S.hit(u, P, 3.6, 9 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
					end },
					{ 3.7, function()
						S.anim(0.4, function(a)
							st.h = 9.6 - 6 * a
							st.y = -4 * a
						end)
						for i = 1, 4 do
							S.fade(posts[i], 0.45)
							S.fade(tops[i], 0.45)
							S.fade(belts[i], 0.3)
						end
					end },
				})
			end, "gate fila")
		end,
	}
end
