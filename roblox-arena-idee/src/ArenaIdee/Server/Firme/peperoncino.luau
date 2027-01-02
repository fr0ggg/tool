-- PEPERONCINO (stella C, arma a raggio): le fiammate normali restano. Al primo uso e poi ogni terzo
-- "GNAM!": il peperoncino ti salta in bocca, diventi tutto rosso (barra "PICCANTE" che si riempie) e
-- dalle orecchie escono sbuffi di vapore fischiando come una teiera ("FIIIIII!"). A terra si accende il
-- ventaglio davanti a te, poi sputi tre vampate sempre piu' lunghe; chi brucia scappa via. Alla fine
-- tiri fuori la lingua: "ACQUA! ACQUA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 30, 20)
	local STEAM = Color3.fromRGB(235, 235, 240)
	local FIRE = Color3.fromRGB(255, 130, 30)

	local function ears(u)
		if not (u.alive and u.root) then
			return
		end
		local head = u.root.Position + UP * 2.2
		local side = u.root.CFrame.RightVector
		S.show("smoke", head + side * 1.1, { c = STEAM, n = 3, r = 1 })
		S.show("smoke", head - side * 1.1, { c = STEAM, n = 3, r = 1 })
	end

	local function eat(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local fire = G.fxColor(item.fx, FIRE)
		local dir = S.dir(u, ps.aim)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)

		-- il peperoncino salta in bocca
		local chili = S.model(item, { height = 1.4 })
		local from = u.root.Position + dir * 2.5 + UP * 0.5
		S.anim(0.35, function(a)
			if chili.Parent and u.root then
				local mouth = u.root.Position + UP * 1.9 + dir * 0.6
				local p = from:Lerp(mouth, a) + UP * math.sin(a * math.pi) * 1.5
				S.place(chili, S.face(p, dir) * CFrame.Angles(0, 0, a * 8))
			end
		end, function()
			S.remove(chili)
			if u.alive then
				S.say(u.model, "GNAM!", RED, 0.6)
			end
		end)

		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.show("tint", u, { c = RED, dur = 2.2 })
				S.show("meter", u, { tx = "PICCANTE", c = RED, c2 = Color3.fromRGB(255, 230, 60), dur = 0.9 })
				ears(u)
			end },
			{ 0.7, function()
				ears(u)
				if u.alive then
					S.say(u.model, "FIIIIII!", STEAM, 0.7)
				end
			end },
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				ears(u)
				-- avviso: il ventaglio a terra
				local me = G.pos(u)
				for i = 1, 4 do
					S.warn(S.ground(me + dir * (i * 4.5)), 1.5 + i * 0.9, 0.6, fire)
				end
			end },
		})

		-- tre vampate, ognuna piu' lunga
		for i = 1, 3 do
			S.seq({
				{ 1.5 + (i - 1) * 0.3, function()
					if not (u.alive and u.root) then
						return
					end
					-- la vampata segue la mira (come la fiammata normale), l'avviso era sul primo ventaglio
					local d = S.dir(u, ps.aim)
					local mouth = u.root.Position + UP * 1.6 + d * 1
					local range = 12 + i * 3
					S.fx("cone", { c = fire, dir = d, from = mouth, range = range })
					S.show("props", mouth + d * 2, { mode = "ball", c = fire, c2 = RED, n = 4, r = 4, size = 0.5 })
					local n = S.cone(u, G.pos(u), d, range, 50, 5 * k, { knock = 14 + i * 6, burn = 1.5, fx = item.fx, bag = w })
					if i == 3 and n > 0 then
						S.show("label", G.pos(u) + d * range * 0.7 + UP * 3, { tx = "FUUUOCO!", c = fire })
					end
				end },
			})
		end

		S.seq({
			{ 2.5, function()
				if not (u.alive and u.root) then
					return
				end
				-- la lingua fuori
				local tongue = S.part({ size = Vector3.new(0.5, 0.15, 0.9), color = Color3.fromRGB(255, 110, 130), life = 1 })
				S.anim(0.8, function(a)
					if tongue.Parent and u.root then
						local p = u.root.Position + UP * 1.5 + dir * (0.9 + 0.2 * math.sin(a * 20))
						tongue.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(-0.4, 0, 0)
					end
				end)
				S.show("bubble", u, { tx = "ACQUA! ACQUA!", c = RED, dur = 1.2 })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return eat(ps, item, w)
		end,
	}
end
