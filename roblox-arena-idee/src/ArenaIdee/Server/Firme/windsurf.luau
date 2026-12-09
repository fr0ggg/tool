-- WINDSURF (stella I, move): la raffica ti spinge avanti come sempre. In piu' la tavola a vela resta giu'
-- e parte da sola in planata, tutta inclinata sul vento, e si ferma accanto al nemico (a terra la corsia e
-- il cerchio sono l'avviso). Arriva la raffica di troppo: "SCUFFIA!", la vela si ribalta di lato e gli
-- crolla addosso piatta, "CIAF!". Poi la vela si rialza da sola come in una partenza dall'acqua,
-- "RIPARTO!", lo sbalza in aria e la tavola se ne va planando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local YEL = Color3.fromRGB(240, 255, 60)
	local WIND = Color3.fromRGB(200, 240, 255)
	local MAST = Color3.fromRGB(60, 60, 70)
	-- pezzi del rig nello spazio della tavola (avanti = -Z, la vela sta dietro all'albero)
	local OFF = {
		board = CFrame.new(0, 0.3, 0),
		mast = CFrame.new(0, 3.9, 0.5) * CFrame.Angles(0, 0, math.pi / 2),
		boom = CFrame.new(0, 3, 2.5) * CFrame.Angles(0, math.pi / 2, 0),
		sail = CFrame.new(0, 4, 2.5) * CFrame.Angles(0, math.pi, 0),
	}

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, WIND)
		local rig = {
			board = S.part({ size = Vector3.new(2, 0.4, 7), color = item.colors[1] or WHITE, life = 3.8 }),
			mast = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.3, 0.3), color = MAST, life = 3.8 }),
			boom = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.25, 0.25), color = MAST, life = 3.8 }),
			sail = S.part({ shape = "Wedge", size = Vector3.new(0.15, 6, 4), color = item.colors[2] or YEL, transp = 0.1, life = 3.8 }),
		}
		local st = { base = CFrame.new(G.pos(u) - UP * 50), roll = 0 }
		local function put()
			for name, p in pairs(rig) do
				if p.Parent then
					local r = (name == "board") and st.roll * 0.3 or st.roll
					p.CFrame = st.base * CFrame.Angles(0, 0, r) * OFF[name]
				end
			end
		end
		put()
		G.after(0.2, function()
			if not (u.alive and rig.board.Parent) then
				return
			end
			local e = S.enemy(u, 60)
			local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
			local from = S.ground(G.pos(u))
			local d = G.flatDir(from, P)
			if d.Magnitude < 0.5 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			-- si ferma in modo che la vela, cadendo di lato, copra proprio il nemico
			local Q = P - side * 4 + d * 2.5
			local A = Q - d * 16
			S.fx("line", { c = c, from = A + UP * 0.2, to = Q + UP * 0.2, w = 1 })
			S.warn(P, 4.5, 1.4, c)
			S.say(rig.sail, "PLANATA!", c, 0.8)
			S.anim(0.9, function(a)
				st.base = S.face(A:Lerp(Q, S.ease.out(a)) + UP * 0.3, d)
				st.roll = -0.3 + 0.08 * math.sin(a * 20)
				put()
			end)
			S.seq({
				-- la raffica di troppo
				{ 1.0, function()
					if not u.alive then
						return
					end
					S.show("smoke", Q - side * 4 + UP * 3, { c = WIND, n = 5 })
					S.fx("line", { c = WIND, from = Q - side * 9 + UP * 4, to = Q + side * 2 + UP * 4, w = 0.4 })
					S.say(Q + UP * 8, "FIIIUUU!", WIND, 0.5)
				end },
				-- SCUFFIA: la vela crolla di lato sul nemico
				{ 1.15, function()
					S.anim(0.25, function(a)
						st.roll = -0.3 - (math.pi / 2 - 0.3) * a * a
						put()
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "SCUFFIA! CIAF!", c = c, size = 1.2 })
						S.fx("drop", { c = c, pos = P })
						S.shake(P, 0.8)
						S.hit(u, P, 4.5, 10 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
					end)
				end },
				-- partenza dall'acqua: la vela si rialza e lo sbalza
				{ 1.9, function()
					if u.alive then
						S.warn(P, 3.5, 0.6, c)
						S.say(rig.sail, "UNO... DUE...", WHITE, 0.6)
					end
				end },
				{ 2.5, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "RIPARTO!", c = item.colors[2] or YEL, size = 1 })
					S.hit(u, P, 3.5, 4 * k, { knock = 10, up = 35, fx = item.fx, bag = bag })
					S.anim(0.4, function(a)
						st.roll = -math.pi / 2 * (1 - S.ease.back(a))
						put()
					end, function()
						local Q0 = st.base.Position
						S.anim(0.6, function(a)
							st.base = S.face(Q0 + d * 18 * a, d)
							put()
						end, function()
							for _, p in pairs(rig) do
								S.fade(p, 0.3)
							end
						end)
					end)
				end },
			})
		end, "windsurf")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
