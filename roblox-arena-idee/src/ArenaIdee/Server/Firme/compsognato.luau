-- COMPSOGNATO (stella I, summon): i sei dinosaurini mordicchiano le caviglie come sempre. Ogni tanto uno
-- fischia "PIII!" e gli altri gli saltano in groppa uno sopra l'altro: "HOP! HOP! HOP!", una TORRE di
-- dinosauri che traballa. Quello in cima urla "SONO ALTISSIMO!", davanti si accende una fila di cerchi e la
-- torre crolla in avanti come un albero: ogni dinosaurino atterra su un cerchio e morde, "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(215, 195, 150)

	local function tower(me, t, rec)
		local model = me.model
		if rec.towerBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(240, 220, 60))
		local h0 = me.height or S.height(model)
		local helpers = {}
		for _, o in ipairs(rec.units) do
			if o ~= me and o.alive and o.model and o.model.Parent and not o.heldBy and #helpers < 3 then
				helpers[#helpers + 1] = o
			end
		end
		rec.towerBusy = true
		S.hold(me, 3)
		local O = S.ground(G.pos(me))
		local f = G.flatDir(O, G.pos(t))
		local side = Vector3.new(-f.Z, 0, f.X)
		me.facing = f
		S.say(model, "PIII!", c, 0.5)
		local n = #helpers
		local st = { wob = 0 }
		-- salgono uno sopra l'altro
		for i = 1, n do
			local hp = helpers[i]
			S.hold(hp, 3)
			G.after(0.15 + (i - 1) * 0.22, function()
				if not (hp.alive and S.alive(rec)) then
					return
				end
				local from = S.ground(G.pos(hp))
				local top = i * h0 * 0.8
				S.say(hp.model, "HOP!", c, 0.4)
				S.anim(0.3, function(a)
					if hp.alive then
						hp.pos = S.ground(from:Lerp(O, a))
						hp.hover = top * a + 2 * math.sin(a * math.pi)
						hp.facing = f
					end
				end)
			end, "compsognato hop")
		end
		-- la torre traballa
		S.loop(function(dt, tt)
			if not S.alive(rec) or tt > 1.7 then
				return false
			end
			if tt > 0.9 then
				st.wob = math.sin(tt * 14) * 0.25
				for i = 1, n do
					local hp = helpers[i]
					if hp.alive then
						hp.pos = S.ground(O + side * st.wob * i)
					end
				end
			end
			return true
		end, 1.8)
		local P, d, L = nil, f, {}
		S.seq({
			-- quello in cima urla e la fila di cerchi si accende
			{ 0.95, function()
				if not (S.alive(rec) and t.alive) then
					return
				end
				local topU = helpers[n] or me
				if topU.model and topU.model.Parent then
					S.say(topU.model, "SONO ALTISSIMO!", c, 0.8)
				end
				P = S.ground(G.pos(t))
				d = G.flatDir(O, P)
				local dist = math.max((Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude, 3)
				for i = 1, math.max(n, 1) do
					L[i] = O + d * (dist * i / math.max(n, 1))
					S.warn(L[i], 2.8, 0.85, c)
				end
			end },
			-- crolla come un albero
			{ 1.8, function()
				if not (P and S.alive(rec)) then
					return
				end
				S.say(O + UP * 5, "CADOOO!", c, 0.6)
				if n == 0 and me.alive then
					-- da solo: un balzo e un morso
					S.anim(0.3, function(a)
						if me.alive then
							me.pos = S.ground(O:Lerp(L[1], a))
						end
					end, function()
						S.show("label", L[1] + UP * 4, { tx = "GNAM!", c = c, size = 0.9 })
						S.hit(me, L[1], 2.8, 5 * k, { knock = 15, stun = 0.3, fx = item.fx, bag = rec })
					end)
					return
				end
				for i = 1, n do
					local hp = helpers[i]
					local top = i * h0 * 0.8
					S.anim(0.3 + i * 0.07, function(a)
						if hp.alive then
							hp.pos = S.ground(O:Lerp(L[i], a))
							hp.hover = top * (1 - a * a)
							hp.facing = d
						end
					end, function()
						if not S.alive(rec) then
							return
						end
						hp.hover = 0
						S.show("smoke", L[i], { c = DUST, n = 1 })
						S.show("label", L[i] + UP * 4, { tx = "GNAM!", c = c, size = 0.7 + i * 0.15 })
						S.hit(hp.alive and hp or me, L[i], 2.8, (i == n and 5 or 3) * k, { knock = 12, stun = 0.3, fx = item.fx, bag = rec })
					end)
				end
			end },
			{ 2.6, function()
				for i = 1, n do
					S.release(helpers[i])
					helpers[i].hover = 0
				end
				S.release(me)
			end },
			{ 3.2, function()
				rec.towerBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.compyN = (rec.compyN or 0) + 1
			u.special = {
				every = 9,
				range = 24,
				pause = 2.6,
				next = G.now() + 0.3 + (rec.compyN - 1) * 0.1,
				fn = function(me, t)
					return tower(me, t, rec)
				end,
			}
		end,
	}
end
