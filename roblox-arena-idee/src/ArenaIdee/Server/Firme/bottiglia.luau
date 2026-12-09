-- BOTTIGLIA (stella S, throw): la bottiglia lanciata che schizza tutto parte come sempre. In piu' davanti a
-- te si posa di fianco una bottiglia gigante con dentro un VELIERO in miniatura: "TERRA IN VISTA!". Il tappo
-- salta, "POP!", dal collo esce un ruscello che corre per terra fino al nemico (la scia e' l'avviso) e il
-- veliero ci scivola fuori, cresce mentre naviga e lo sperona: "SPLASH!". In fondo vira su un'onda, "VIRA!",
-- e torna indietro per una seconda passata. Poi fa "TUUU!" e si rimpicciolisce di nuovo dentro la bottiglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(90, 170, 110)
	local CORK = Color3.fromRGB(170, 125, 80)
	local WATER = Color3.fromRGB(80, 170, 255)
	local SAIL = Color3.fromRGB(245, 240, 225)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GLASS
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local B = U + d * 4 + UP * 1.5
		local AX = CFrame.lookAt(B, B + d) * CFrame.Angles(0, math.pi / 2, 0)
		local N = B + d * 4.2
		local Z = P + d * 5
		local L = 3.8
		local body = S.part({ shape = "Cylinder", size = Vector3.new(5, 3, 3), color = cG, mat = "Glass", transp = 0.55, life = L, cf = AX + UP * 12 })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.3, 1.3), color = cG, mat = "Glass", transp = 0.45, life = L, cf = AX + d * 3.3 + UP * 12 })
		local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.05, 1.05), color = CORK, mat = "Wood", life = L, cf = AX + d * 4.5 + UP * 12 })
		local river = S.part({ size = Vector3.new(3, 0.15, 0.2), color = c, mat = "Glass", transp = 0.35, life = L })
		local ship = S.prop("boat", "sailboat", { item.colors[2] or CORK, SAIL, c }, 5)
		S.remove(ship, L)
		local st = { pos = B - d * 1 + UP * 0.2, face = d, sc = 0.22, roll = 0, len = 0 }
		S.loop(function(dt, t)
			if not ship.Parent then
				return false
			end
			pcall(function()
				ship:ScaleTo(math.max(0.1, st.sc))
			end)
			local cf = CFrame.lookAt(st.pos, st.pos + st.face) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.08 + st.roll)
			S.place(ship, cf + UP * math.abs(math.sin(t * 5)) * 0.3 * st.sc)
			if st.len > 0.2 then
				local a = Vector3.new(N.X, P.Y + 0.1, N.Z)
				river.Size = Vector3.new(3, 0.15, st.len)
				river.CFrame = CFrame.lookAt(a + d * (st.len / 2), a + d * st.len)
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			local y = UP * 12 * (1 - a * a)
			body.CFrame = AX + y
			neck.CFrame = AX + d * 3.3 + y
			cork.CFrame = AX + d * 4.5 + y
		end, function()
			S.show("label", B + UP * 3, { tx = "TUNF!", c = cG, size = 0.7 })
			S.say(body, "TERRA IN VISTA!", SAIL, 0.8)
		end)
		local total = (Z - N).Magnitude
		local function sail(from, to, t, dmg, up, seen, shrink)
			local last = from
			S.anim(t, function(a)
				local p = from:Lerp(to, S.ease.inOut(a))
				st.pos = Vector3.new(p.X, P.Y + 0.3, p.Z)
				if shrink then
					st.sc = (a > 0.7) and (1 - (a - 0.7) / 0.3 * 0.78) or 1
				else
					st.sc = math.min(1, 0.22 + a * 2)
				end
				if u.alive and st.sc > 0.5 then
					local hits = S.sweep(u, last + UP * 2.5, st.pos + UP * 2.5, 3.2, dmg * k, { knock = 14, up = up, fx = item.fx, bag = rec }, seen)
					if #hits > 0 then
						S.show("label", st.pos + UP * 6, { tx = "SPLASH!", c = c, size = 1 })
						S.fx("geyser", { c = c, pos = st.pos, r = 3.5 })
					end
				end
				last = st.pos
			end)
		end
		S.seq({
			{ 0.5, function()
				S.show("label", N + UP * 2, { tx = "POP!", c = CORK, size = 0.8 })
				S.fly(cork, cork.Position, N + d * 3 + UP * 0.4, 0.4, 4, nil, 2)
				S.anim(0.35, function(a)
					st.len = math.max(0.3, total * S.ease.out(a))
				end)
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.05, function()
				sail(B - d * 1, Z, 0.75, 8, 10, {}, false)
			end },
			{ 1.85, function()
				S.say(ship, "VIRA!", SAIL, 0.5)
				S.warn(P, 4, 0.7, c)
				local sd = d:Cross(UP).Unit
				S.anim(0.4, function(a)
					local ang = math.pi * S.ease.inOut(a)
					st.face = d * math.cos(ang) + sd * math.sin(ang)
					st.roll = math.sin(a * math.pi) * 0.4
				end)
				S.show("props", Z + UP, { mode = "ball", c = c, n = 8, size = 0.5 })
			end },
			{ 2.3, function()
				st.roll = 0
				st.face = -d
				sail(Z, N, 0.7, 6, 18, {}, true)
			end },
			{ 3.0, function()
				S.say(body, "TUUU!", SAIL, 0.5)
				S.anim(0.3, function(a)
					st.pos = N:Lerp(B, a) + UP * (P.Y + 0.3 - N.Y)
				end)
			end },
			{ 3.35, function()
				for _, p in ipairs({ body, neck, cork, river }) do
					S.fade(p, 0.3)
				end
				S.fade(ship, 0.3)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "bottiglia")
		end,
	}
end
