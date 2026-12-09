-- FACCINA ARRABBIATA (stella O, shoot): il getto di fuoco resta. Ogni tanto ti salta fuori accanto una
-- faccina rossa che fa i capricci: "GRR!". Pesta i piedi... cioe' salta! Tre salti verso il nemico, ognuno
-- piu' alto e piu' arrabbiato, "GRRR!" "GRRRR!", diventando sempre piu' grossa e lasciando sbuffi di fumo
-- e bruciature per terra. L'ultimo salto le atterra addosso (il cerchio avvisa): "BASTA!", e un anello di
-- fuoco si allarga tutto attorno. Poi si sgonfia, imbarazzata: "...SCUSA.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 40)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local SMOKE = Color3.fromRGB(90, 90, 95)
	local CRIES = { "GRR!", "GRRR!", "GRRRR!" }

	local function tantrum(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, ORANGE)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local ok, face = pcall(S.model, item, { height = 2.4 })
		if not (ok and face) then
			return
		end
		S.remove(face, 3.2)
		local s0 = 1
		pcall(function()
			s0 = face:GetScale()
		end)
		local st = { pos = O + side * 2.5 + UP * 1.2, sq = 0 }
		S.loop(function(dt, t)
			if not face.Parent then
				return false
			end
			local shake = Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.08
			S.place(face, CFrame.lookAt(st.pos + shake, st.pos + shake - d) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.1))
			return true
		end, 3.2)
		S.say(face, CRIES[1], cR, 0.5)
		S.show("tint", face, { c = cR, dur = 2 })
		S.warn(P, 5, 1.6, c)
		-- tre salti, ognuno piu' alto e piu' grosso
		local stops = { O + side * 1.6 + (P - O) * 0.35, O + side * 0.8 + (P - O) * 0.68, P }
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.5, function()
				if not face.Parent then
					return
				end
				local from = st.pos
				local to = stops[i] + UP * (1 + i * 0.3)
				local big = 1 + i * 0.3
				S.anim(0.45, function(a)
					st.pos = from:Lerp(to, a) + UP * ((2 + i * 1.5) * 4 * a * (1 - a))
					pcall(function()
						face:ScaleTo(s0 * (big - 0.3 + 0.3 * a))
					end)
				end, function()
					S.show("smoke", to + UP * 1.5, { c = SMOKE, n = 4 })
					S.fx("thud", { pos = stops[i], r = 1.5 + i * 0.5 })
					if i < 3 then
						S.say(face, CRIES[i + 1], cR, 0.45)
						S.show("props", stops[i] + UP * 0.5, { mode = "cube", c = c, c2 = SMOKE, n = 5, size = 0.3 })
					end
				end)
			end, "faccina_arrabbiata salto")
		end
		-- atterra sul nemico
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BASTA!", c = cR, size = 1.4 })
				S.shake(P, 1)
				S.hit(u, P, 4, 7 * k, { knock = 10, up = 10, fx = item.fx, bag = w })
				S.warn(P, 7, 0.6, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.fx("nova", { c = c, pos = P, r = 7 })
				S.show("ring", P + UP * 0.5, { c = c, n = 2, r = 7 })
				S.hit(u, P, 7, 4 * k, { knock = 22, burn = 1.5, fx = item.fx, bag = w })
				S.say(face, "...SCUSA.", ORANGE, 0.7)
				pcall(function()
					S.grow(face, s0 * 1.9, s0 * 0.6, 0.6)
				end)
				S.fade(face, 0.8)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.rageT or 0) then
				return
			end
			w.rageT = G.now() + 4
			G.after(0.1, function()
				tantrum(ps, item, w)
			end, "faccina_arrabbiata")
		end,
	}
end
