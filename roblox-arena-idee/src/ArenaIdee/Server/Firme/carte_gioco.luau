-- CARTE DA GIOCO (stella G, sparo): i ventagli di carte normali restano. Al primo colpo e poi ogni sesto
-- le carte volano accanto al nemico e si aprono in un VENTAGLIO gigante di carte in piedi, come in mano a
-- un prestigiatore: "SCEGLI UNA CARTA!" (cerchio d'avviso). Lui non fa in tempo: "TROPPO TARDI!", il
-- ventaglio si richiude di scatto e le carte lo spazzano via tutte insieme, "FRRRAP!". Poi il mazzo chiuso
-- torna da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local RED = Color3.fromRGB(210, 40, 50)
	local N = 9

	local function fan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or WHITE
		local c2 = G.fxColor(item.fx, item.colors[2] or RED)
		local foe = S.enemy(u, 40)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 14, ps.aim)
		local fwd = G.flatDir(G.pos(u), P)
		if fwd.Magnitude < 0.5 then
			fwd = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local len = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		local O = P + side * (len * 0.8) + UP * 2
		local toFoe = -side
		local ae = math.atan2(toFoe.Z, toFoe.X)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		S.say(u.model, "UN BEL TRUCCO...", c2, 0.7)
		local cards, ang = {}, {}
		local st = { open = 0, shut = 0, on = true }
		for i = 1, N do
			cards[i] = S.part({ size = Vector3.new(0.08, 3.2, len), color = (i % 2 == 0) and c2 or c1, life = 2.8 })
			cards[i].CFrame = u.root.CFrame * CFrame.new(0, 1.5, -1)
			ang[i] = ae + 0.5 + (i - 1) / (N - 1) * 2.4
		end
		local function place()
			for i = 1, N do
				if cards[i].Parent then
					local a = ae + 0.5 + (ang[i] - ae - 0.5) * st.open
					a = a + ((ae - 0.35) - a) * st.shut
					local dir = Vector3.new(math.cos(a), 0, math.sin(a))
					local mid = O + dir * (len / 2) + UP * (i * 0.02)
					cards[i].CFrame = CFrame.lookAt(mid, mid + dir)
				end
			end
		end
		-- le carte volano dalla tua mano al perno del ventaglio
		for i = 1, N do
			local cd = cards[i]
			S.fly(cd, cd.Position, O, 0.25, 3, nil, 2)
		end
		S.seq({
			{ 0.3, function()
				S.loop(function(dt, t)
					if not (st.on and cards[1].Parent) then
						return false
					end
					place()
					return true
				end, 2)
				S.anim(0.35, function(a)
					st.open = S.ease.back(a)
				end)
				S.say(O + UP * 4, "SCEGLI UNA CARTA!", c1, 0.8)
				S.warn(P, 3.5, 0.95, c2)
			end },
			{ 1.0, function()
				S.say(O + UP * 4, "TROPPO TARDI!", c2, 0.5)
			end },
			{ 1.25, function()
				if not (u.alive and u.root) then
					return
				end
				local hit = false
				S.anim(0.2, function(a)
					st.shut = a * a
					if not hit and a > 0.75 then
						hit = true
						S.show("label", P + UP * 5, { tx = "FRRRAP!", c = c2, size = 1.3 })
						S.fx("poof", { c = c1, pos = P + UP, r = 3 })
						S.hit(u, P, 3.5, 10 * k, { knock = 22, up = 5, stun = 0.5, fx = item.fx, bag = w })
					end
				end)
			end },
			{ 1.75, function()
				st.on = false
				for i = 1, N do
					local cd = cards[i]
					if cd.Parent and u.alive and u.root then
						G.after(i * 0.03, function()
							if cd.Parent and u.root then
								S.fly(cd, cd.Position, u.root.Position + UP * 1.5, 0.3, 2, function()
									S.remove(cd)
								end, 2)
							end
						end, "carte torno")
					end
				end
				S.show("sparkle", O, { c = c1, n = 8 })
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
			return fan(ps, item, w)
		end,
	}
end
