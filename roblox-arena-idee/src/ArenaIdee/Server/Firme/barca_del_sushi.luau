-- BARCA DEL SUSHI (stella S, mount): la barchetta di legno che corre e spruzza salsa resta. Ogni tanto si
-- ferma e grida "SALVAGENTE!": dal ponte lancia un MAKI gigante legato a una cima, che vola come un
-- salvagente e atterra attorno al nemico (il cerchio e' l'avviso), "PLOP!", tenendolo dentro. Poi "TIRA
-- SU!": la cima si tende di colpo e il maki salta in alto come uno yo-yo, portandosi dietro il nemico, e
-- torna a bordo con un saltello: "MAKI RECUPERATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NORI = Color3.fromRGB(35, 55, 40)
	local RICE = Color3.fromRGB(250, 250, 245)
	local CUKE = Color3.fromRGB(120, 200, 90)
	local ROPE = Color3.fromRGB(220, 200, 150)

	local function toss(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[2] or Color3.fromRGB(210, 50, 40)
		local c = G.fxColor(item.fx, CUKE)
		S.hold(me, 2.9)
		local P = S.ground(G.pos(t))
		local L = 3
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local nori = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3, 3), color = NORI, life = L })
		local rice = S.part({ shape = "Cylinder", size = Vector3.new(1.25, 2.6, 2.6), color = RICE, life = L })
		local cuke = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 1, 1), color = CUKE, life = L })
		local rope = S.part({ size = Vector3.new(0.25, 0.25, 1), color = ROPE, mat = "Fabric", life = L })
		-- pos = centro del maki, r = quanto e' grande, slack = cima molle che pende
		local st = { pos = nil, r = 1, slack = 1.5 }
		local function deck()
			return S.cf(model).Position + UP * (S.height(model) * 0.5 + 1)
		end
		st.pos = deck()
		S.loop(function(dt, tt)
			if not nori.Parent then
				return false
			end
			if not model.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, tt * 2, 0) * flat
			local r = st.r
			nori.Size = Vector3.new(1.2, 3 * r, 3 * r)
			rice.Size = Vector3.new(1.25, 2.6 * r, 2.6 * r)
			cuke.Size = Vector3.new(1.3, 1 * r, 1 * r)
			nori.CFrame = cf
			rice.CFrame = cf
			cuke.CFrame = cf
			local a = deck()
			local b = st.pos
			local mid = (a + b) / 2 - UP * st.slack
			local len = (b - a).Magnitude
			rope.Size = Vector3.new(0.25, 0.25, math.max(0.5, len))
			rope.CFrame = CFrame.lookAt(mid, mid + (b - a))
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "SALVAGENTE!", cR, 0.7)
		S.seq({
			{ 0.2, function()
				S.warn(P, 3.6, 0.9, c)
			end },
			{ 0.3, function()
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P + UP * 0.7, a) + UP * (7 * math.sin(a * math.pi))
					st.r = 1 + 1.4 * a
				end)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 4, { tx = "PLOP!", c = RICE, size = 0.9 })
				S.show("ring", P + UP * 0.5, { c = Color3.fromRGB(120, 190, 255), r = 5 })
				S.hit(me, P, 3.6, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.3, function()
				S.show("bubble", P + UP * 5, { tx = "TIRA SU!", c = cR })
				S.warn(P, 3.6, 0.65, c)
				S.anim(0.6, function(a)
					st.slack = 1.5 * (1 - a)
				end)
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "OPLA'!", c = CUKE, size = 1.2 })
				S.hit(me, P, 3.6, 9 * k, { knock = 6, up = 30, stun = 0.3, fx = item.fx, bag = rec })
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from + UP * 9 * S.ease.out(a)
				end, function()
					local top = st.pos
					S.anim(0.45, function(a)
						st.pos = top:Lerp(deck(), a) + UP * (3 * math.sin(a * math.pi))
						st.r = 2.4 - 1.4 * a
					end)
				end)
			end },
			{ 2.8, function()
				S.say(model, "MAKI RECUPERATO!", RICE, 0.6)
				for _, p in ipairs({ nori, rice, cuke, rope }) do
					S.fade(p, 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 8,
				range = 30,
				pause = 2.9,
				next = G.now() + 0.4,
				fn = function(me, t)
					return toss(me, t, rec)
				end,
			}
		end,
	}
end
