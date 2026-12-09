-- SPECCHIETTO (stella Q, shield): lo specchietto che rimanda indietro i colpi si apre come sempre. In piu'
-- ne salta fuori uno GIGANTE, rosa e argento, che va verso il nemico a saltelli aprendosi e chiudendosi
-- come una bocca chiacchierona: "CLAC! CLAC!". All'ultimo salto si spalanca proprio sopra di lui (il
-- cerchio e' l'avviso), "ECCOTI!", e si chiude di scatto: "CLAP!". Dentro brilla tutto e quando si riapre
-- lo specchio lo rispedisce in aria con un lampo: "RIFLESSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local PINK = Color3.fromRGB(255, 150, 200)
	local GLASS = Color3.fromRGB(215, 240, 255)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function chatter(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local far = (Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude
		local A0 = A + d * math.min(4, far * 0.3)
		local L = 3.4
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 5, 5), color = cS, mat = "Metal", life = L })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 5, 5), color = cP, life = L })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 4.3, 4.3), color = GLASS, neon = true, life = L })
		local st = { pos = A0, lid = 0, hop = 0 }
		S.loop(function()
			if not base.Parent then
				return false
			end
			local F = CFrame.lookAt(st.pos + UP * (0.4 + st.hop), st.pos + UP * (0.4 + st.hop) + d)
			base.CFrame = F * FLAT
			local hinge = F * CFrame.new(0, 0.35, 2.5) * CFrame.Angles(st.lid, 0, 0)
			top.CFrame = hinge * CFrame.new(0, 0.3, -2.5) * FLAT
			glass.CFrame = hinge * CFrame.new(0, -0.05, -2.5) * FLAT
			return u.alive
		end, L)
		local function hop(from, to, t0, last)
			S.seq({
				{ t0, function()
					S.anim(0.08, function(a)
						st.lid = 0.9 * (1 - a)
					end)
					S.anim(0.35, function(a)
						st.pos = from:Lerp(to, a)
						st.hop = 3 * 4 * a * (1 - a)
					end, function()
						st.hop = 0
						S.anim(0.12, function(a)
							st.lid = (last and 1.7 or 0.9) * S.ease.out(a)
						end)
						if not last then
							S.show("label", to + UP * 4, { tx = "CLAC!", c = cP, size = 0.7 })
							S.show("ring", to + UP * 0.3, { c = GLASS, r = 3 })
						end
					end)
				end },
			})
		end
		S.anim(0.2, function(a)
			st.lid = 0.9 * a
		end)
		S.say(base, "BLA BLA... CLAC!", cP, 0.6)
		local Q1 = A0:Lerp(P, 0.4)
		local Q2 = A0:Lerp(P, 0.75)
		hop(A0, Q1, 0.25, false)
		hop(Q1, Q2, 0.7, false)
		S.seq({
			{ 1.05, function()
				S.warn(P, 3.4, 1.05, c)
			end },
		})
		hop(Q2, P, 1.15, true)
		S.seq({
			{ 1.6, function()
				S.say(P + UP * 6, "ECCOTI!", cP, 0.5)
			end },
			{ 2.02, function()
				S.anim(0.08, function(a)
					st.lid = 1.7 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "CLAP!", c = cS, size = 1.2 })
					S.hit(u, P, 3.4, 9 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = bag })
					S.show("sparkle", P + UP * 2, { c = GLASS, n = 8 })
				end)
				S.warn(P, 3.4, 0.6, GLASS)
			end },
			{ 2.7, function()
				S.anim(0.1, function(a)
					st.lid = 1.6 * a
				end)
				if not u.alive then
					return
				end
				S.flash(P + UP * 2, GLASS, 6)
				S.show("label", P + UP * 7, { tx = "RIFLESSO!", c = GLASS, size = 1.2 })
				S.hit(u, P, 3.4, 5 * k, { knock = 10, up = 18, fx = item.fx, bag = bag })
			end },
			{ 3.05, function()
				S.fade(base, 0.3)
				S.fade(top, 0.3)
				S.fade(glass, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				chatter(ps, item)
			end, "specchietto")
		end,
	}
end
