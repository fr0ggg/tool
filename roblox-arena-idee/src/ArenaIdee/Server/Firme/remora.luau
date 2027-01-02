-- REMORA (stella I, summon): i pesci ventosa si attaccano come sempre, ma ogni tanto uno alza la pinna come
-- un pollice, "PASSAGGIO?". Nessuno si ferma... e allora salta lui sulla schiena del nemico: "SCHLUP!".
-- Ma l'autostop e' contagioso: arrivano le remore piccole e si attaccano una sotto l'altra, "ANCH'IO!",
-- "E IO!", "C'E' POSTO?", una coda penzolante che lo appesantisce finche' resta inchiodato: "TROPPO PESO!".
-- Poi "SI SCENDE!" (il cerchio avvisa) e si staccano tutte insieme, "PLOP PLOP PLOP!", e lui viene sbalzato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(80, 85, 95)
	local PAD = Color3.fromRGB(160, 160, 170)
	local SEA = Color3.fromRGB(120, 200, 255)
	local NB = 3

	local function pile(me, t, rec)
		local model = me.model
		if me.autostop or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		local cB = item.colors[1] or GREY
		local cP = item.colors[2] or PAD
		me.autostop = true
		S.hold(me, 2.6)
		local A = S.ground(me.pos)
		local d = G.flatDir(A, G.pos(t))
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h0 = me.hover or 0
		-- la pinna-pollice alzata
		local top = S.cf(model).Position + UP * (S.height(model) * 0.5)
		local thumb = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.4, 0.9), color = cB, cf = S.face(top + UP * 0.7, d), life = 0.6 })
		S.say(model, "PASSAGGIO?", c, 0.6)
		-- le remore piccole: corpo + ventosa a righe
		local babies = {}
		for i = 1, NB do
			babies[i] = {
				body = S.part({ size = Vector3.new(0.6, 0.5, 1.8), color = cB, transp = 1, life = 2.7 }),
				disc = S.part({ size = Vector3.new(0.5, 0.12, 0.9), color = cP, mat = "Fabric", transp = 1, life = 2.7 }),
				on = false,
				from = nil,
				a = 0,
			}
		end
		-- stuck: la remora grande e' sulla sua schiena; pos: ultimo punto noto del nemico
		local st = { stuck = false, done = false, pos = G.pos(t), sway = 0 }
		local function chain(i, E, time)
			return E + d * (1.4 + i * 0.75) + UP * (0.8 - i * 0.85) + Vector3.new(-d.Z, 0, d.X) * math.sin(time * 5 + i) * 0.3 * st.sway
		end
		S.loop(function(dt, time)
			if not (me.alive and model.Parent and S.alive(rec)) then
				return false
			end
			if t.alive then
				st.pos = G.pos(t)
			end
			if st.stuck then
				me.pos = S.ground(st.pos) + d * 0.9
				me.hover = h0 + 2.2
			end
			for i = 1, NB do
				local b = babies[i]
				if b.on and b.body.Parent then
					local goal = chain(i, st.pos, time)
					local p = b.from and b.from:Lerp(goal, b.a) + UP * 3 * b.a * (1 - b.a) or goal
					local cf = CFrame.lookAt(p, p - UP * 0.2 + d) * CFrame.Angles(-1.2, 0, 0)
					b.body.CFrame = cf
					b.disc.CFrame = cf * CFrame.new(0, 0.3, 0)
				end
			end
			return not st.done
		end, 2.6)
		local Q
		S.seq({
			{ 0.4, function()
				S.remove(thumb)
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				S.say(model, "SALGO IO!", c, 0.5)
				S.warn(S.ground(G.pos(t)), 2.6, 0.55, c)
				local from = me.pos
				S.anim(0.5, function(a)
					if me.alive and t.alive then
						me.pos = from:Lerp(S.ground(G.pos(t)) + d * 0.9, a)
						me.hover = h0 + 2.2 * a + 2 * math.sin(a * math.pi)
					end
				end)
			end },
			{ 0.95, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.stuck = true
				S.show("label", st.pos + UP * 3, { tx = "SCHLUP!", c = cP, size = 1 })
				S.hit(me, S.ground(st.pos), 2.6, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.05, function()
				local lines = { "ANCH'IO!", "E IO!", "C'E' POSTO?" }
				for i = 1, NB do
					G.after((i - 1) * 0.2, function()
						if not (st.stuck and me.alive) then
							return
						end
						local b = babies[i]
						b.from = st.pos + Vector3.new(-d.Z, 0, d.X) * (i % 2 == 0 and 7 or -7) + UP * 3
						b.on = true
						b.body.Transparency = 0
						b.disc.Transparency = 0
						S.anim(0.2, function(a)
							b.a = a
						end, function()
							b.from = nil
							st.sway = i / NB
							S.say(b.body, lines[i], c, 0.5)
							if t.alive then
								S.status(t, "slow", 1.5, 0.3 + i * 0.15, me)
							end
						end)
					end, "remora piccola")
				end
			end },
			{ 1.6, function()
				if not (st.stuck and me.alive) then
					return
				end
				Q = S.ground(st.pos)
				S.say(model, "SI SCENDE!", c, 0.6)
				S.warn(Q, 3.2, 0.6, c)
				-- tutto quel peso lo inchioda li' mentre si preparano a staccarsi
				if t.alive then
					S.show("label", Q + UP * 5, { tx = "TROPPO PESO!", c = cP, size = 0.8 })
					S.status(t, "stun", 0.6, 1, me)
				end
			end },
			{ 2.2, function()
				local wasStuck = st.stuck
				st.stuck = false
				st.done = true
				me.hover = h0
				if not (wasStuck and Q and me.alive and S.alive(rec)) then
					return
				end
				me.pos = Q - d * 3
				S.show("label", Q + UP * 6, { tx = "PLOP PLOP PLOP!", c = c, size = 1.3 })
				S.fx("pop", { c = c, pos = Q + UP * 2, r = 3 })
				for i = 1, NB do
					local b = babies[i]
					if b.body.Parent then
						local p = b.body.Position
						local away = p + Vector3.new(-d.Z, 0, d.X) * (i - 2) * 5 + d * 3 + UP * 2
						S.fly(b.body, p, away, 0.4, 3)
						S.fly(b.disc, p, away, 0.4, 3)
						S.fade(b.body, 0.4)
						S.fade(b.disc, 0.4)
					end
				end
				S.hit(me, Q, 3.2, 8 * k, { knock = 22, up = 12, fx = item.fx, bag = rec })
			end },
			{ 2.5, function()
				me.autostop = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.remN = (rec.remN or 0) + 1
			u.special = {
				every = 8,
				range = 26,
				pause = 2.6,
				next = G.now() + 0.3 + (rec.remN - 1) * 4,
				fn = function(me, t)
					return pile(me, t, rec)
				end,
			}
		end,
	}
end
