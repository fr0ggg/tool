-- CAPTCHA (stella F, trappola): la trappola dei semafori si piazza come sempre. In piu' attorno al nemico
-- piu' vicino compare a terra una griglia 3x3 di caselle bianche: "SELEZIONA I SEMAFORI". Tre caselle
-- (sempre anche la sua) diventano rosse con un semaforino sopra: c'e' un attimo per scappare. Poi la
-- spunta: le caselle scelte scoppiano ("VERIFICA FALLITA!") e chi c'era sopra resta bloccato a pensare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local BLUE = Color3.fromRGB(60, 110, 230)
	local RED = Color3.fromRGB(230, 50, 50)
	local LIGHTS = { Color3.fromRGB(230, 50, 50), Color3.fromRGB(255, 200, 40), Color3.fromRGB(60, 200, 90) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cb = item.colors[2] or BLUE
			local cr = G.fxColor(item.fx, RED)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local f = G.flatDir(G.pos(u), P)
				local s = Vector3.new(-f.Z, 0, f.X)
				local CELL = 3.7
				local tiles = {}
				for i = 0, 8 do
					local x, z = i % 3 - 1, math.floor(i / 3) - 1
					local c = P + s * x * CELL + f * z * CELL
					tiles[i + 1] = { c = c, p = S.part({ size = Vector3.new(3.4, 0.2, 3.4), cf = S.face(c + UP * 0.1, f), color = item.colors[1] or WHITE, transp = 0.15, life = 2.4 }) }
				end
				S.show("label", P + UP * 7, { tx = "SELEZIONA I SEMAFORI", c = cb })
				-- la casella centrale (la sua) + due a caso
				local pick = { 5 }
				local a = math.random(1, 4)
				local b = math.random(6, 9)
				pick[2], pick[3] = a, b
				G.after(0.35, function()
					for j = 1, 3 do
						local tl = tiles[pick[j]]
						if tl.p.Parent then
							tl.p.Color = cr
							tl.p.Material = Enum.Material.Neon
							tl.p.Transparency = 0.4
						end
						S.warn(tl.c, 2.4, 0.7, cr)
						-- semaforino: palo + tre luci
						S.part({ size = Vector3.new(0.25, 2.2, 0.25), cf = CFrame.new(tl.c + UP * 1.1), color = Color3.fromRGB(60, 60, 60), life = 1.2 })
						for l = 1, 3 do
							S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), cf = CFrame.new(tl.c + UP * (2.9 - l * 0.5)), color = LIGHTS[l], neon = true, life = 1.2 })
						end
					end
					S.say(P + UP * 4, "NON SEI UN ROBOT, VERO?", cb, 0.7)
				end, "captcha")
				G.after(1.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local done = {}
					for j = 1, 3 do
						local tl = tiles[pick[j]]
						S.fx("pop", { c = cr, pos = tl.c + UP, r = 2.4 })
						local list = S.targets(u.team, tl.c, 2.4)
						for i = 1, #list do
							local v = list[i].u
							if not done[v] then
								done[v] = true
								S.hitOne(u, v, 7 * k, { knock = 10, stun = 1.2, fx = item.fx, bag = rec })
								S.show("label", v, { tx = "VERIFICA FALLITA!", c = cr })
								S.show("glitch", v, { c = cb, dur = 1 })
							end
						end
					end
					for i = 1, 9 do
						if tiles[i].p.Parent then
							S.fade(tiles[i].p, 0.6)
						end
					end
				end, "captcha")
			end, "captcha")
		end,
	}
end
