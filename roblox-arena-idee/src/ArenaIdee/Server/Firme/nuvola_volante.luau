-- NUVOLA VOLANTE (stella G, cavalcatura): la nuvoletta carica come sempre. Ogni tanto si ferma e chiede
-- gentile "VUOI UN PASSAGGIO?": una nuvoletta piccola si stacca e scivola sotto i piedi del nemico (cerchio
-- bianco a terra). "SALI A BORDO!": lo solleva in alto e lo porta a spasso... poi "OPS!", si sfa in vapore
-- e lui cade giu' con un bel "PLOF!". La nuvola grande intanto ride: "AH AH! PASSAGGIO FINITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local SKY = Color3.fromRGB(150, 210, 255)

	local function ride(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cw = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, SKY)
		S.hold(me, 2.6)
		S.say(model, "VUOI UN PASSAGGIO?", c, 1)
		local P = S.ground(G.pos(t))
		S.warn(P, 3.5, 0.8, c)
		-- la nuvoletta: tre palle bianche che stanno insieme
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.8, 2.4) * (i == 2 and 1.3 or 1), color = cw, mat = "SmoothPlastic", transp = 0.1, life = 2.6 })
		end
		local st = { c = me.pos + UP * 2, carried = {} }
		S.anim(0.8, function(a)
			st.c = (me.pos + UP * 2):Lerp(P + UP * 0.8, S.ease.inOut(a))
		end)
		S.loop(function(dt, tt)
			if not puffs[2].Parent then
				return false
			end
			local v = st.carried[1]
			if v and v.alive and tt > 0.85 then
				st.c = G.pos(v) - UP * 3
			end
			for i = 1, 3 do
				if puffs[i].Parent then
					puffs[i].CFrame = CFrame.new(st.c + Vector3.new((i - 2) * 1.5, math.sin(tt * 5 + i) * 0.25, 0))
				end
			end
			return true
		end, 2.6)
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SALI A BORDO!", c = c })
				local _, list = S.hit(me, P, 3.5, 5 * k, { knock = 4, up = 60, fx = item.fx, bag = rec })
				for i = 1, math.min(2, #(list or {})) do
					st.carried[i] = list[i].u
					S.status(list[i].u, "lift", 0.8, 1, me)
				end
				if #st.carried > 0 then
					S.say(model, "AH AH! PASSAGGIO FINITO!", cw, 1.2)
				end
			end },
			{ 1.6, function()
				local where = st.c
				for i = 1, 3 do
					S.remove(puffs[i])
				end
				S.fx("poof", { c = cw, pos = where, r = 3 })
				S.show("label", where + UP * 4, { tx = "OPS!", c = cw })
				for i = 1, #st.carried do
					local v = st.carried[i]
					if v.alive then
						S.show("glyphs", v, { tx = "!", c = c, n = 3, dur = 0.6 })
					end
				end
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, #st.carried do
					local v = st.carried[i]
					if v.alive then
						local at = S.ground(G.pos(v))
						S.show("label", at + UP * 4, { tx = "PLOF!", c = cw, size = 1.1 })
						S.fx("thud", { pos = at, r = 3 })
						S.hitOne(me, v, 7 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return ride(me, t, rec)
				end,
			}
		end,
	}
end
