-- REMORA (stella I, summon): i pesci ventosa si attaccano come sempre, ma ogni tanto uno fa l'AUTOSTOP:
-- alza la pinna come un pollice, "PASSAGGIO?", e a terra si accende la riga verso il nemico (l'avviso).
-- Poi gli salta in testa e si incolla con la ventosa a strisce, "SCHLUP!": se ne sta li' come un cappello
-- a farsi portare in giro, lo rallenta e intanto lo sbocconcella ("CIUC! CIUC!"). Alla fine si stacca
-- con un "PLOP!" che lo spinge via: "GRAZIE DEL PASSAGGIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(80, 85, 95)
	local PAD = Color3.fromRGB(160, 160, 170)
	local SEA = Color3.fromRGB(120, 200, 255)

	local function hitch(me, t, rec)
		local model = me.model
		if me.autostop or not (model and model.Parent and t and t.alive and S.alive(rec)) or t.remoraSopra then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		me.autostop = true
		S.hold(me, 3.5)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h0 = me.hover or 0
		-- la pinna-pollice e la ventosa a strisce sulla testa
		local thumb = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.4, 0.9), color = item.colors[1] or GREY, life = 3.4 })
		local pad = S.part({ size = Vector3.new(0.9, 0.12, 1.4), color = PAD, mat = "Fabric", life = 3.4 })
		local st = { thumb = 0, stuck = false }
		S.loop(function(dt, tt)
			if not (pad.Parent and me.alive and model.Parent) then
				return false
			end
			local cf = S.cf(model)
			local top = cf.Position + UP * (S.height(model) * 0.5)
			pad.CFrame = S.face(top, me.facing or d)
			thumb.CFrame = S.face(top + UP * (0.7 * st.thumb) - (me.facing or d) * 0.6, me.facing or d) * CFrame.Angles(0, math.pi, 0)
			thumb.Transparency = 1 - st.thumb
			if st.stuck and t.alive then
				local tp = G.pos(t)
				me.pos = Vector3.new(tp.X, S.ground(tp).Y, tp.Z)
				me.hover = 5
			end
			return tt < 3.4
		end, 3.5)
		S.anim(0.3, function(a)
			st.thumb = a
		end)
		S.say(model, "PASSAGGIO?", c, 0.8)
		S.fx("line", { c = c, from = me.pos + UP * 0.2, to = P + UP * 0.2, w = 0.6 })
		S.warn(P, 2.5, 0.75, c)
		local function off()
			st.stuck = false
			t.remoraSopra = nil
		end
		S.seq({
			-- salto in testa: SCHLUP
			{ 0.75, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				st.thumb = 0
				local from = me.pos
				S.anim(0.22, function(a)
					if me.alive and t.alive then
						me.pos = from:Lerp(S.ground(G.pos(t)), a)
						me.hover = h0 + (5 - h0) * a
					end
				end, function()
					if not (me.alive and t.alive and S.alive(rec)) then
						return
					end
					st.stuck = true
					t.remoraSopra = true
					S.show("label", G.pos(t) + UP * 5, { tx = "SCHLUP!", c = c, size = 1.1 })
					S.hitOne(me, t, 4 * k, { knock = 0, slow = 2.2, fx = item.fx, bag = rec })
				end)
			end },
			-- sbocconcella
			{ 1.5, function()
				if st.stuck and me.alive and t.alive then
					S.show("label", G.pos(t) + UP * 6, { tx = "CIUC!", c = PAD, size = 0.7 })
					S.hitOne(me, t, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end
			end },
			{ 2.1, function()
				if st.stuck and me.alive and t.alive then
					S.show("label", G.pos(t) + UP * 6, { tx = "CIUC! CIUC!", c = PAD, size = 0.7 })
					S.hitOne(me, t, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end
			end },
			-- PLOP: si stacca
			{ 2.8, function()
				if not st.stuck then
					off()
					return
				end
				off()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local tp = G.pos(t)
				S.show("label", tp + UP * 5, { tx = "PLOP!", c = c, size = 1.2 })
				S.fx("pop", { c = c, pos = tp + UP * 2, r = 2 })
				if t.alive then
					S.hitOne(me, t, 4 * k, { knock = 30, up = 15, fx = item.fx, bag = rec })
				end
				local from = me.pos
				local to = S.ground(from - d * 4)
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
						me.hover = 5 * (1 - a) + h0 * a
					end
				end)
				S.say(model, "GRAZIE DEL PASSAGGIO!", c, 0.9)
			end },
			{ 3.3, function()
				off()
				me.autostop = nil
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
				pause = 3.2,
				next = G.now() + 0.5 + (rec.remN - 1) * 4,
				fn = function(me, t)
					return hitch(me, t, rec)
				end,
			}
		end,
	}
end
