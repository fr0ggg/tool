-- INVIDIA (stella K, raggio): il raggio verde che avvelena resta. Al primo colpo e poi ogni terzo, sotto il
-- nemico spunta un quadrato di prato con lo steccato bianco e il cartello "PIU' VERDE!": e' L'ERBA DEL
-- VICINO, e tu sbuffi "UFFA! E' PIU' VERDE!". L'erba cresce a vista d'occhio e luccica (cerchio verde),
-- finche' i fili d'erba scattano in su tutti insieme: "SBRANG!", il nemico vola via un po' avvelenato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(70, 220, 70)
	local DARK = Color3.fromRGB(40, 150, 50)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local WOOD = Color3.fromRGB(190, 140, 90)

	local function lawn(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.lawnBusy = G.now() + 3
		local k = S.mul(item)
		local cG = item.colors[1] or GRASS
		local c = G.fxColor(item.fx, cG)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local face = S.face(P, d)
			local R = 4
			local L = 3
			local parts = {}
			local function add(spec, cf)
				spec.life = 2.9
				spec.cf = cf
				local p = S.part(spec)
				parts[#parts + 1] = p
				return p
			end
			add({ size = Vector3.new(8, 0.3, 8), color = cG, mat = "Grass" }, face * CFrame.new(0, 0.15, 0))
			-- lo steccato bianco sui quattro lati
			for i = 0, 3 do
				local rot = face * CFrame.Angles(0, i * math.pi / 2, 0)
				add({ size = Vector3.new(8, 1.2, 0.25), color = WHITE }, rot * CFrame.new(0, 0.9, -4))
			end
			local post = add({ size = Vector3.new(0.25, 2.6, 0.25), color = WOOD }, face * CFrame.new(3.2, 1.3, 3.2))
			add({ size = Vector3.new(2.6, 1, 0.15), color = WHITE }, face * CFrame.new(3.2, 2.6, 3.25))
			S.say(post, "PIU' VERDE!", DARK, 1)
			-- i fili d'erba (cunei): crescono e poi scattano
			local blades = {}
			for i = 1, 8 do
				local a = i * math.pi / 4
				local off = Vector3.new(math.cos(a) * 2.2, 0, math.sin(a) * 2.2)
				blades[i] = { p = add({ shape = "Wedge", size = Vector3.new(0.3, 0.2, 0.8), color = (i % 2 == 0) and DARK or cG }, face), off = off, a = a }
			end
			local st = { h = 0.2 }
			S.loop(function(dt, t)
				if not blades[1].p.Parent then
					return false
				end
				for i = 1, #blades do
					local b = blades[i]
					local sway = math.sin(t * 6 + i) * 0.15
					b.p.Size = Vector3.new(0.3, st.h, 0.8)
					b.p.CFrame = CFrame.new(P + b.off + UP * (0.3 + st.h / 2)) * CFrame.Angles(0, -b.a, sway)
				end
				return t < 2.8
			end, 2.9)
			S.say(u.model, "UFFA! E' PIU' VERDE!", c, 1)
			S.warn(P, R, 0.9, c)
			S.anim(0.9, function(a)
				st.h = 0.2 + 2.3 * a
			end)
			S.seq({
				{ 0.55, function()
					S.show("sparkle", P + UP * 2, { c = cG, n = 8 })
					S.hit(u, P, R, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = w })
				end },
				{ 0.95, function()
					if not u.alive then
						return
					end
					S.anim(0.15, function(a)
						st.h = 2.5 + 4.5 * S.ease.back(a)
					end)
					S.show("label", P + UP * 7, { tx = "SBRANG!", c = c, size = 1.3 })
					S.show("props", P + UP * 2, { c = cG, c2 = DARK, n = 10, mode = "wedge" })
					S.hit(u, P, R, L * 2.5 * k, { knock = 14, up = 30, fx = item.fx, bag = w })
				end },
				{ 1.8, function()
					S.say(P + UP * 4, "TSK!", DARK, 0.6)
					for i = 1, #parts do
						if parts[i].Parent then
							S.fade(parts[i], 0.5)
						end
					end
				end },
			})
		end, "invidia")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.lawnBusy or 0) then
				return
			end
			lawn(ps, item, w)
		end,
	}
end
