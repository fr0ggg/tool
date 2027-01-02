-- TASSISTA (stella R, mount): "Taxi!" e si sale tutti a bordo, come sempre. Ogni tanto il tassista frena e
-- l'INSEGNA del tetto si stacca e vola sopra il nemico come un piccolo dirigibile giallo: "CORSA SPECIALE!".
-- Sotto di lei si accende il cerchio (l'avviso) e le quattro lettere cadono giu' una alla volta,
-- "T!", "A!", "X!", "I!", bonk bonk bonk bonk sulla testa del nemico. L'insegna vuota torna sul tetto, si
-- accende di verde e il tassista saluta col clacson: "PI-PIII! ALLA PROSSIMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local GREEN = Color3.fromRGB(70, 220, 110)
	local TXT = { "T!", "A!", "X!", "I!" }

	local function sign(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local c = G.fxColor(item.fx, cY)
		S.hold(me, 2.9)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local roofH = math.max(3, S.height(model)) + 0.8
		local box = S.part({ size = Vector3.new(4.6, 1.2, 1.2), color = item.colors[2] or BLACK, life = L })
		local letters = {}
		for i = 1, 4 do
			letters[i] = S.part({ size = Vector3.new(0.9, 0.9, 1.3), color = cY, neon = true, life = L })
		end
		local st = { pos = me.pos + UP * roofH, drop = {}, home = false }
		S.loop(function(dt, tt)
			if not (box.Parent and model.Parent) then
				return false
			end
			if st.home then
				st.pos = me.pos + UP * roofH
			end
			local F = CFrame.fromMatrix(st.pos + UP * math.sin(tt * 4) * 0.2, side, UP)
			box.CFrame = F
			for i = 1, 4 do
				if not st.drop[i] then
					letters[i].CFrame = F * CFrame.new((i - 2.5) * 1.05, 0.9, 0)
				end
			end
			return true
		end, L)
		S.say(model, "CORSA SPECIALE!", cY, 0.7)
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
		end)
		S.warn(P, 3, 1.5, c)
		for i = 1, 4 do
			G.after(0.75 + (i - 1) * 0.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.drop[i] = true
				local l = letters[i]
				local p0 = l.Position
				S.anim(0.25, function(a)
					if l.Parent then
						l.CFrame = CFrame.new(p0:Lerp(P + UP * 3, a * a)) * CFrame.Angles(0, a * 4, 0)
					end
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * (5 + i * 0.6), { tx = TXT[i], c = cY, size = 1 })
					S.hit(me, P, 3, ((i == 4) and 5 or 3) * k, { knock = (i == 4) and 10 or 2, stun = (i == 4) and 0.6 or nil, fx = item.fx, bag = rec })
					S.fade(l, 0.3)
				end)
			end, "tassista lettera")
		end
		G.after(2.0, function()
			local from2 = st.pos
			S.anim(0.4, function(a)
				st.pos = from2:Lerp(me.pos + UP * roofH, a)
			end, function()
				st.home = true
				if box.Parent then
					box.Color = GREEN
					box.Material = Enum.Material.Neon
				end
				if model.Parent then
					S.say(model, "PI-PIII! ALLA PROSSIMA!", GREEN, 0.6)
				end
			end)
		end, "tassista ritorno")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 22,
				pause = 2.9,
				next = G.now() + 0.3,
				fn = function(me, t)
					return sign(me, t, rec)
				end,
			}
		end,
	}
end
