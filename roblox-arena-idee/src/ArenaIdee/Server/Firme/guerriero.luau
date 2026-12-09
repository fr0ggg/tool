-- GUERRIERO (stella E, arma): i colpi di spadone normali restano. Al primo colpo e poi ogni 5 parte la
-- CARICA: pianti lo spadone a terra, alzi lo scudo e lanci il grido di battaglia ("PER L'ARENA!",
-- un'onda rossa e un po' di corazza). Poi tre colpi, ognuno col suo avviso a terra: SCUDATA che spinge
-- ("SBAM!"), FENDENTE largo di lato con lo spadone strappato dal terreno ("FIUUU!") e infine il SALTO
-- con colpo dall'alto che lascia un piccolo cratere ("CRASH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local RED = Color3.fromRGB(200, 40, 40)

	local function charge(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or RED)
		local steel = item.colors[1] or STEEL
		local e = S.enemy(u, 16)
		local dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 2.8)
		-- lo spadone piantato e lo scudo alzato
		local plant = S.ground(G.pos(u) + dir * 2)
		local blade = S.part({ size = Vector3.new(0.3, 4.5, 0.9), cf = CFrame.new(plant + UP * 1.8), color = steel, mat = "Metal", life = 1.8 })
		local guard = S.part({ size = Vector3.new(0.4, 0.4, 2), cf = CFrame.new(plant + UP * 4.2), color = item.colors[2] or Color3.fromRGB(120, 80, 50), life = 1.8 })
		local shield = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = c, mat = "Metal", life = 2.4 })
		local bashOut = 0
		S.loop(function(dt, t)
			if t > 2.3 or not (u.alive and u.root and shield.Parent) then
				S.remove(shield)
				return false
			end
			local cf = CFrame.lookAt(G.pos(u), G.pos(u) + dir)
			shield.CFrame = cf * CFrame.new(-0.6, 1.2, -1.4 - bashOut * 2) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 2.5)
		S.say(u.model, "PER L'ARENA!", c, 1)
		S.show("ring", G.pos(u), { c = c, r = 8 })
		S.fx("thud", { pos = plant, r = 2 })
		G.buff(u, "armor", 0.5, 2.6)
		-- 1) scudata
		local p1 = S.ground(G.pos(u) + dir * 4)
		S.warn(p1, 3.5, 0.6, c)
		G.after(0.6, function()
			if not u.alive then
				return
			end
			S.anim(0.25, function(a)
				bashOut = math.sin(a * math.pi)
			end)
			S.hit(u, p1, 3.5, 5 * k, { knock = 45, fx = item.fx, bag = w })
			S.show("label", p1 + UP * 4, { tx = "SBAM!", c = c })
			-- 2) fendente largo: lo spadone torna in mano
			S.warn(S.ground(G.pos(u) + dir * 4), 6, 0.6, steel)
		end, "guerriero")
		G.after(1.2, function()
			S.remove(blade)
			S.remove(guard)
			if not u.alive then
				return
			end
			S.fx("swing", { arc = 160, c = steel, model = u.model, n = 1, reach = 7, spin = 1 })
			S.cone(u, G.pos(u), dir, 8, 160, 6 * k, { knock = 30, fx = item.fx, bag = w })
			S.show("label", G.pos(u) + dir * 4 + UP * 4, { tx = "FIUUU!", c = steel })
			-- 3) salto: l'avviso dove atterrera'
			local land = S.ground(G.pos(u) + dir * 7)
			S.warn(land, 4.5, 0.8, c)
			G.motion(u, "impulse", UP * 50 + dir * 20)
			G.after(0.8, function()
				if not u.alive then
					return
				end
				S.fx("crater", { pos = land, r = 4 })
				S.fx("quake", { pos = land, r = 6 })
				S.shake(land, 1.2)
				S.hit(u, land, 4.5, 8 * k, { knock = 35, up = 25, stun = 0.4, fx = item.fx, bag = w })
				S.show("label", land + UP * 4, { tx = "CRASH!", c = c, size = 1.3 })
				S.show("props", land + UP, { mode = "cube", c = Color3.fromRGB(140, 120, 100), n = 10, size = 0.5 })
			end, "guerriero")
		end, "guerriero")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return charge(ps, item, w)
		end,
	}
end
