-- GATE D'IMBARCO (stella P, build): il gate chiuso che non fa passare nessuno resta. In piu' attorno al
-- nemico spuntano da terra quattro PALETTI coi nastri estensibili della fila: "PREGO, IN FILA!". I nastri
-- blu corrono da un paletto all'altro e lo chiudono in un quadrato (l'avviso), poi "ZAC!" si riavvolgono
-- di colpo e lo strattonano, stordito. Per finire due paletti tirano indietro un nastro come una FIONDA,
-- "TIIIRA..." (il cerchio avvisa), e lo sparano via: "IMBARCO PRIORITARIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(195, 200, 210)
	local BLUE = Color3.fromRGB(40, 80, 200)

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
			rec.life = 4
			rec.expires = G.now() + 4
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
			local L = 3.8
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				-- angoli: 1 e 2 dalla parte tua (la fionda), 3 e 4 dietro al nemico
				local corner = { P - d * 4 - side * 4, P - d * 4 + side * 4, P + d * 4 + side * 4, P + d * 4 - side * 4 }
				local posts, tops, belts = {}, {}, {}
				for i = 1, 4 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 0.5, 0.5), color = cS, mat = "Metal", life = L })
					tops[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cB, life = L })
					belts[i] = S.part({ size = Vector3.new(0.15, 0.7, 1), color = cB, mat = "Fabric", transp = 1, life = L })
				end
				local sling = S.part({ size = Vector3.new(0.15, 0.7, 1), color = cB, mat = "Fabric", transp = 1, life = L })
				local st = { y = -4, len = 0, pull = nil }
				S.loop(function(dt, t)
					if not (posts[1].Parent and S.alive(rec)) then
						return false
					end
					for i = 1, 4 do
						local b = corner[i] + UP * st.y
						posts[i].CFrame = CFrame.new(b + UP * 1.8) * CFrame.Angles(0, 0, math.pi / 2)
						tops[i].CFrame = CFrame.new(b + UP * 3.7)
						local a = corner[i] + UP * 3
						local nx = corner[i % 4 + 1] + UP * 3
						belt(belts[i], a, a:Lerp(nx, st.len))
					end
					if st.pull then
						local mid = st.pull + UP * 3
						belt(belts[1], corner[1] + UP * 3, mid)
						belt(sling, corner[2] + UP * 3, mid)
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
						-- la fionda: il nastro tra i due paletti davanti a te viene tirato indietro
						local front = P - d * 4
						st.pull = front
						S.anim(0.7, function(a)
							st.pull = front - d * 5 * S.ease.out(a)
						end)
						S.show("label", P - d * 6 + UP * 6, { tx = "TIIIRA...", c = cS, size = 0.8 })
						S.warn(P, 4, 1.0, Color3.fromRGB(255, 70, 50))
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local back = st.pull
						S.anim(0.12, function(a)
							st.pull = back:Lerp(P + d * 2, a)
						end, function()
							S.show("label", P + UP * 8, { tx = "IMBARCO PRIORITARIO!", c = c, size = 1.2 })
							S.fx("jump", { c = cB, pos = P })
							S.hit(u, P, 4, 9 * k, { knock = 46, up = 14, fx = item.fx, bag = rec })
							S.show("confetti", P + UP * 3, { c = cB, c2 = cS, n = 10 })
						end)
					end },
					{ 3.2, function()
						st.pull = nil
						S.anim(0.4, function(a)
							st.y = -4 * a
						end)
						for i = 1, 4 do
							S.fade(posts[i], 0.4)
							S.fade(tops[i], 0.4)
							S.fade(belts[i], 0.3)
						end
						S.fade(sling, 0.3)
					end },
				})
			end, "gate fila")
		end,
	}
end
