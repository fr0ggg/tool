-- ROBOT CLOWN (stella N, summon): i pagliacci meccanici che si gonfiano e scoppiano in coriandoli restano.
-- In piu' uno di loro fa il numero della TESTA A MOLLA: "OPLA'!", la testa col naso rosso schizza via su una
-- lunga molla e rimbalza tre volte in testa al nemico ("BOING! BOING! BOING!", il cerchio avvisa). Al terzo
-- rimbalzo suona il naso, "PEPE'!", e il nemico resta tutto confuso. Poi la molla si riavvolge di colpo:
-- "SDOING!", e la testa torna al suo posto... storta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local N = 6

	local function boing(me, target, rec)
		local model = me.model
		if rec.boingBusy or not (model and model.Parent and S.alive(rec) and target and target.alive) then
			return false
		end
		rec.boingBusy = true
		G.after(2.6, function()
			rec.boingBusy = nil
		end, "robot clown")
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local cY = item.colors[3] or YELLOW
		local c = G.fxColor(item.fx, cY)
		S.hold(me, 2.3)
		local P = S.ground(G.pos(target))
		local L = 2.4
		local A = me.pos + UP * 4.2
		local head = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = Color3.fromRGB(245, 245, 245), life = L })
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cR, life = L })
		local hat = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = cY, life = L })
		local coils = {}
		for i = 1, N do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = cS, mat = "Metal", life = L })
		end
		local st = { pos = A, tilt = 0 }
		S.loop(function()
			if not head.Parent then
				return false
			end
			local f = G.flatDir(A, P)
			if f.Magnitude < 0.1 then
				f = Vector3.new(0, 0, -1)
			end
			local cf = CFrame.lookAt(st.pos, st.pos + f) * CFrame.Angles(0, 0, st.tilt)
			head.CFrame = cf
			nose.CFrame = cf * CFrame.new(0, 0, -1.1)
			hat.CFrame = cf * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, N do
				local p = A:Lerp(st.pos - UP * 1, i / (N + 1))
				local dd = (st.pos - A)
				local axis = dd.Magnitude > 0.1 and dd.Unit or UP
				coils[i].CFrame = CFrame.lookAt(p, p + axis) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, (i % 2) * 0.4)
			end
			return true
		end, L)
		S.say(model, "OPLA'!", cY, 0.6)
		S.warn(P, 3.5, 1.6, c)
		S.anim(0.3, function(a)
			st.pos = A + UP * 3 * S.ease.back(a)
		end)
		local function jump(from, t)
			S.anim(t, function(a)
				st.pos = from:Lerp(P + UP * 3.2, a) + UP * math.sin(a * math.pi) * 5
				st.tilt = math.sin(a * math.pi * 2) * 0.4
			end)
		end
		local hits = { { 0.75, 3, "BOING!" }, { 1.15, 3, "BOING!" }, { 1.55, 6, "PEPE'!" } }
		S.seq({
			{ 0.35, function()
				jump(A + UP * 3, 0.4)
			end },
			{ 0.75, function()
				jump(P + UP * 3.2, 0.4)
			end },
			{ 1.15, function()
				jump(P + UP * 3.2, 0.4)
			end },
		})
		for i = 1, #hits do
			local h = hits[i]
			G.after(h[1], function()
				if not (S.alive(rec) and model.Parent and head.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = h[3], c = (i == 3) and cR or cY, size = 0.8 + i * 0.15 })
				if i < 3 then
					S.hit(me, P, 3.5, h[2] * k, { knock = 0, fx = item.fx, bag = rec })
				else
					S.show("confetti", P + UP * 4, { c = cR, c2 = cY, n = 10 })
					local _, list = S.hit(me, P, 3.5, h[2] * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1.5, 1, me)
					end
				end
			end, "robot clown boing")
		end
		G.after(1.7, function()
			if not head.Parent then
				return
			end
			S.say(head, "SDOING!", cS, 0.5)
			local from = st.pos
			S.anim(0.25, function(a)
				st.pos = from:Lerp(A, a * a)
				st.tilt = 0.5 * a
			end)
		end, "robot clown molla")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.3,
				fn = function(me, target)
					return boing(me, target, rec)
				end,
			}
		end,
	}
end
