-- SCOPA (stella E, arma): le spazzate normali restano. Al primo colpo e poi ogni sesto, "GRANDI PULIZIE!":
-- una scopa gigante compare davanti a te e spazza tre volte a destra e a sinistra, sollevando nuvolette di
-- polvere; ogni passata (prima si vede la striscia d'avviso) spinge i nemici di lato come briciole.
-- Poi a terra spunta una paletta: la scopa ammucchia tutti dentro, "TUTTO PULITO!", e il mucchio fa PUF.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(190, 175, 150)
	local PAN = Color3.fromRGB(60, 150, 220)

	local function cleanup(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DUST)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local center = S.ground(G.pos(u) + dir * 9)
		local L = 7 * math.clamp(item.size or 1, 0.8, 1.6)
		item.ready = math.max(item.ready or 0, G.now() + 3)
		S.say(u.model, "GRANDI PULIZIE!", DUST, 1)
		local broom = S.model(item, { height = L })
		S.remove(broom, 3.2)
		-- la scopa ruota attorno a un perno sopra il centro, setole a terra
		local function pose(ang, lift)
			if broom.Parent then
				local pivot = center + UP * (L * 0.9 + lift)
				S.place(broom, CFrame.lookAt(pivot, pivot + dir) * CFrame.Angles(0, 0, ang) * CFrame.new(0, -L * 0.5, 0))
			end
		end
		pose(-0.9, 1)
		local sides = { 1, -1, 1 }
		for i = 1, 3 do
			local t0 = (i - 1) * 0.6
			local s = sides[i]
			S.seq({
				{ t0, function()
					-- striscia d'avviso sul lato verso cui spazzera'
					S.warn(center - side * s * 2, 4.5, 0.55, c)
				end },
				{ t0 + 0.55, function()
					if not (u.alive and broom.Parent) then
						return
					end
					S.anim(0.2, function(a)
						pose(s * (-0.9 + 1.8 * a), 0)
					end)
					S.show("smoke", center, { c = DUST, n = 5 })
					S.fx("swing", { model = broom, c = DUST, arc = 120, reach = L * 0.6, n = i })
					-- il colpo parte dal lato opposto: spinta laterale
					S.hit(u, center, 6, 3 * k, { knock = 0, fx = item.fx, bag = w })
					local list = S.targets(u.team, center, 6)
					for j = 1, #list do
						G.knock(list[j].u, -side * s * 30 + UP * 8)
					end
				end },
			})
		end
		-- la paletta e il mucchio finale
		local pile = S.ground(center + dir * 3)
		S.seq({
			{ 1.7, function()
				if not u.alive then
					return
				end
				local pan = S.part({ size = Vector3.new(4, 0.25, 3), cf = S.face(pile + UP * 0.15, -dir), color = PAN, life = 1.8 })
				local lip = S.part({ size = Vector3.new(4, 1.2, 0.25), cf = S.face(pile + UP * 0.7 + dir * 1.5, -dir), color = PAN, life = 1.8 })
				S.say(pan, "PALETTA!", PAN, 0.6)
				S.warn(pile, 8, 0.6, c)
				S.remove(lip, 1.8)
			end },
			{ 2.3, function()
				if not (u.alive and broom.Parent) then
					return
				end
				S.anim(0.25, function(a)
					pose(0.9 - 0.9 * a, 1.5 * a)
				end)
				local list = S.targets(u.team, pile, 8)
				for j = 1, #list do
					local o = list[j].u
					G.knock(o, G.flatDir(G.pos(o), pile) * math.min(40, (G.pos(o) - pile).Magnitude * 5) + UP * 6)
				end
				S.hit(u, pile, 8, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = w })
				S.show("smoke", pile, { c = DUST, n = 8 })
				S.show("label", pile + UP * 5, { tx = "TUTTO PULITO!", c = Color3.new(1, 1, 1) })
				S.fx("poof", { pos = pile + UP, r = 4, c = DUST })
				S.fade(broom, 0.6)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return cleanup(ps, item, w)
		end,
	}
end
