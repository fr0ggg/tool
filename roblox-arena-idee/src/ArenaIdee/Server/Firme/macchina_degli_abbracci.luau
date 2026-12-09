-- MACCHINA DEGLI ABBRACCI (stella M, summon): il robottino abbraccia i nemici come sempre. Ogni tanto si
-- ferma, gli si accende un cuore sul petto e annuncia "ABBRACCIO DI GRUPPO!": attorno al nemico si alza un
-- girotondo di cuscini rosa morbidi (il cerchio e' l'avviso) che si stringe piano piano, "STRINGI
-- STRINGI...", e porta tutti al centro. Li' arriva il "COCCOLONE!": una strizzatina gentile tra i cuscini,
-- cuoricini ovunque. Poi i cuscini rimbalzano via, "PUFF! GRAZIE AMICI!", e liberano tutti con una spintarella.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local HEART = Color3.fromRGB(255, 80, 130)
	local N = 10

	local function groupHug(me, t, rec)
		if rec.hugBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.hugBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, HEART)
		local P = S.ground(G.pos(t))
		local L = 3.1
		S.hold(me, 2.9)
		local heart = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = L })
		local pil = {}
		for i = 1, N do
			pil[i] = S.part({ size = Vector3.new(2.2, 1.6, 1.2), color = (i % 2 == 0) and cP or cW, mat = "Fabric", life = L })
		end
		local st = { r = 9, h = -1.5, spin = 0, beat = 1 }
		S.loop(function(dt, tt)
			if not heart.Parent then
				return false
			end
			if me.model and me.model.Parent then
				local s = 1 + 0.25 * math.abs(math.sin(tt * 6)) * st.beat
				heart.Size = Vector3.new(1.2, 1.2, 1.2) * s
				heart.CFrame = CFrame.new(G.pos(me) + UP * 2.4) * CFrame.new(G.flatDir(G.pos(me), P) * 0.9)
			end
			st.spin = st.spin + dt * 0.8
			for i = 1, N do
				local a = st.spin + i * math.pi * 2 / N
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * (st.h + math.sin(tt * 5 + i) * 0.3)
				pil[i].CFrame = CFrame.lookAt(q, Vector3.new(P.X, q.Y, P.Z))
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "ABBRACCIO DI GRUPPO!", c, 0.9)
		S.anim(0.35, function(a)
			st.h = -1.5 + 3 * S.ease.back(a)
		end)
		S.warn(P, 9, 1, c)
		S.seq({
			{ 0.95, function()
				S.say(P + UP * 6, "STRINGI STRINGI...", cP, 0.7)
				S.anim(0.45, function(a)
					st.r = 9 - 6.2 * S.ease.inOut(a)
				end)
				if not S.alive(rec) then
					return
				end
				-- tutti verso il centro, senza danni: e' un abbraccio
				local list = S.targets and S.targets(me.team, P, 9.5) or {}
				for i = 1, #list do
					local o = list[i].u
					if o and o.alive then
						local v = P - G.pos(o)
						v = Vector3.new(v.X, 0, v.Z)
						if v.Magnitude > 1 then
							G.knock(o, v.Unit * math.min(30, v.Magnitude * 4) + UP * 6)
						end
					end
				end
			end },
			{ 1.45, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "COCCOLONE!", c = c, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = HEART, n = 10 })
				S.anim(0.3, function(a)
					st.r = 2.8 - 0.8 * math.sin(a * math.pi)
				end)
				local _, list = S.hit(me, P, 4, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "stun", 0.8)
				end
				S.warn(P, 4, 0.75, cP)
			end },
			{ 2.2, function()
				st.beat = 0
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PUFF!", c = cW, size = 1.1 })
				S.say(me.model, "GRAZIE AMICI!", cP, 0.7)
				S.show("ring", P + UP, { c = cP, r = 6 })
				S.anim(0.35, function(a)
					st.r = 2.8 + 8 * S.ease.out(a)
					st.h = 1.5 + 3 * math.sin(a * math.pi)
				end)
				S.hit(me, P, 4, 4 * k, { knock = 16, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				for i = 1, N do
					S.fade(pil[i], 0.35)
				end
				S.fade(heart, 0.35)
				rec.hugBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.hugN = (rec.hugN or 0) + 1
			if rec.hugN ~= 1 then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.3,
				fn = function(me, t)
					return groupHug(me, t, rec)
				end,
			}
		end,
	}
end
