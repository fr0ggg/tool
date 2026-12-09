-- INCHINO (stella K, shield): la riverenza che fa passare i colpi sopra la testa resta. In piu' sopra di te
-- compare un CILINDRO gigante che saltella davanti al nemico e gli fa il galante: "PRIMA LEI!" (il cerchio
-- e' l'avviso). Poi si inchina cosi' profondo che la tesa gratta per terra e gli passa sotto i piedi come
-- una paletta: "SCIUUP!", e lo lancia per aria. Il cilindro si raddrizza tutto fiero: "MILLE GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function bow(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local black = item.colors[1] or Color3.fromRGB(25, 25, 30)
		local red = item.colors[2] or Color3.fromRGB(200, 30, 40)
		local c = G.fxColor(item.fx, red)
		local L = 2.8
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.6, 2.6) * sz, color = black, life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.6, 4.6) * sz, color = black, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.7, 2.7) * sz, color = red, life = L })
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		-- st.cf = il cappello (asse Y = cupola, origine = centro della tesa)
		local st = { cf = S.face(G.pos(u) + UP * 5.5, d) }
		local function put()
			local H = st.cf
			brim.CFrame = H * CFrame.Angles(0, 0, math.pi / 2)
			band.CFrame = H * CFrame.new(0, 0.5 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			crown.CFrame = H * CFrame.new(0, 1.6 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
		end
		put()
		-- si mette davanti al nemico, girato verso di lui
		local Q = S.ground(P - d * 3.4 * sz) + UP * 2.4 * sz
		local from = st.cf.Position
		S.anim(0.45, function(a)
			if crown.Parent then
				st.cf = S.face(from:Lerp(Q, a) + UP * math.sin(a * math.pi) * 3, d)
				put()
			end
		end)
		S.seq({
			{ 0.5, function()
				S.say(crown, "PRIMA LEI!", GOLD, 0.7)
				S.warn(P, 4 * sz, 0.85, c)
				-- un piccolo inchino di prova
				S.anim(0.3, function(a)
					if crown.Parent then
						st.cf = S.face(Q, d) * CFrame.Angles(-math.sin(a * math.pi) * 0.25, 0, 0)
						put()
					end
				end)
			end },
			{ 1.0, function()
				if not (u.alive and crown.Parent) then
					return
				end
				-- l'inchino profondo: la tesa scende e scivola in avanti sotto i piedi del nemico
				S.anim(0.35, function(a)
					local b = S.ease.inOut(a)
					st.cf = S.face(Q + d * 2.4 * sz * b - UP * 1.4 * sz * b, d) * CFrame.Angles(-1.45 * b, 0, 0)
					put()
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SCIUUP!", c = GOLD, size = 1.3 })
					S.show("sparkle", P + UP * 2, { c = GOLD, c2 = red, n = 8 })
					local _, list = S.hit(u, P, 4 * sz, 9 * k, { knock = 10, up = 34, fx = item.fx, bag = bag })
					for n = 1, #(list or {}) do
						S.status(list[n].u, "stun", 0.6, 1, u)
					end
				end)
			end },
			{ 1.6, function()
				if not crown.Parent then
					return
				end
				local bent = st.cf
				S.anim(0.4, function(a)
					st.cf = bent:Lerp(S.face(Q, d), S.ease.out(a))
					put()
				end)
				S.say(crown, "MILLE GRAZIE!", GOLD, 0.7)
			end },
			{ 2.3, function()
				S.show("sparkle", Q + UP * 3, { c = GOLD, c2 = red, n = 8 })
				S.fade(crown, 0.3)
				S.fade(brim, 0.3)
				S.fade(band, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bow(ps, item)
		end,
	}
end
