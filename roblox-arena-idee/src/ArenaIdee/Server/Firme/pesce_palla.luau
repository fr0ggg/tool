-- PESCE PALLA (stella D, creatura bomba): non scoppia piu' appena tocca qualcuno. Ogni colpo che
-- riceve lo fa gonfiare un po' ("PUFF!") e gli spunta un aculeo in piu'. Quando un nemico e' vicino si
-- ferma, si gonfia tre volte sempre piu' tondo con il cerchio d'avviso che cresce ("PFF... PFFF...")
-- e alla fine scoppia "PFFFFT!": gli aculei schizzano in tutte le direzioni (piu' era gonfio, piu' fa male).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPIKE = Color3.fromRGB(240, 230, 190)

	local function scaleOf(model)
		local s = 1
		pcall(function()
			s = model:GetScale()
		end)
		if type(s) ~= "number" or s <= 0 then
			s = 1
		end
		return s
	end

	local function setup(me, rec)
		local model = me.model
		if not model then
			return
		end
		local s0 = scaleOf(model)
		local st = { puff = 0, busy = false }
		local last = me.hp or 0
		local ready = 0
		-- 1) ogni colpo ricevuto lo gonfia (al massimo 4 volte)
		local old = me.onHp
		me.onHp = function(x)
			if old then
				old(x)
			end
			local hp = x.hp or 0
			if hp < last and x.alive and not st.busy and st.puff < 4 and G.now() >= ready then
				ready = G.now() + 0.6
				st.puff = st.puff + 1
				S.grow(model, s0 * (1 + (st.puff - 1) * 0.15), s0 * (1 + st.puff * 0.15), 0.25)
				S.show("label", G.pos(x) + UP * 3, { tx = "PUFF!", c = rec.item.colors[1] or SPIKE, size = 0.6 })
			end
			last = hp
		end
		-- 2) il grande scoppio
		me.special = {
			every = 6,
			range = 12,
			pause = 3,
			fn = function(m, t)
				if st.busy or not (S.alive(rec) and model.Parent and t and t.alive) then
					return false
				end
				st.busy = true
				local item = rec.item
				local k = S.mul(item)
				local c = G.fxColor(item.fx, item.colors[1] or SPIKE)
				S.hold(m, 2)
				local p = S.ground(m.pos)
				local base = s0 * (1 + st.puff * 0.15)
				for i = 1, 3 do
					S.seq({
						{ (i - 1) * 0.4, function()
							if model.Parent and m.alive then
								S.grow(model, base * (1 + (i - 1) * 0.25), base * (1 + i * 0.25), 0.3)
								S.say(model, i == 3 and "PFFF...!" or "PFF...", c, 0.4)
								S.warn(S.ground(m.pos), 5 + i * 1.6 + st.puff, 1.3 - (i - 1) * 0.4, c)
							end
						end },
					})
				end
				S.seq({
					{ 1.3, function()
						if not (m.alive and S.alive(rec)) then
							return
						end
						p = S.ground(m.pos)
						local r = 9.8 + st.puff
						S.show("label", p + UP * 5, { tx = "PFFFFT!", c = c })
						S.fx("spikes", { pos = p, r = r, c = c })
						-- aculei che volano via a raggiera
						for i = 1, 10 do
							local a = i / 10 * math.pi * 2
							local d = Vector3.new(math.cos(a), 0, math.sin(a))
							local sp = S.part({ size = Vector3.new(0.3, 0.3, 1.6), cf = CFrame.lookAt(p + UP * 2, p + UP * 2 + d), color = SPIKE, life = 0.7 })
							S.fly(sp, p + UP * 2, p + d * r + UP * 0.5, 0.35, 1.5)
						end
						S.hit(m, p, r, (12 + st.puff * 3) * k, { knock = 45, fx = item.fx, bag = rec })
						S.show("smoke", p + UP, { c = c, n = 6 })
						G.kill(m, nil)
					end },
				})
				return true
			end,
		}
	end

	return {
		spec = { atk = "bite" },
		onUnit = function(u, rec)
			setup(u, rec)
		end,
	}
end
