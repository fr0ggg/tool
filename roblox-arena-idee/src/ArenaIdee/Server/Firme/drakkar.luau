-- DRAKKAR (stella H, cavalcatura): la nave lunga carica all'assalto come sempre. Ogni tanto si ferma e la
-- TESTA DI DRAGO intagliata sulla prua si sveglia: "CRIIIC...", il collo di legno si allunga a pezzi fino
-- al nemico e bussa su di lui come il batacchio di un portone (il cerchio e' l'avviso): "TOC! TOC!".
-- "C'E' NESSUNO?"... nessuna risposta: allora il drago carica all'indietro e da' la bussata grossa, "BONK!",
-- che lo spedisce lontano. Poi il collo torna a posto e l'equipaggio esulta: "HURRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local WHITE = Color3.fromRGB(240, 235, 220)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local NS = 4

	local function knock(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local wood = item.colors[1] or WOOD
		local red = item.colors[2] or RED
		local c = G.fxColor(item.fx, red)
		local h = S.height(model)
		me.busy = true
		S.hold(me, 2.7)
		local M = G.pos(me)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local prow = S.ground(M) + d * 3.5 + UP * (h + 0.8)
		local L = 2.8
		local segs = {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(1.1, 1.1, 1), color = (i % 2 == 0) and wood or red, mat = "Wood", life = L })
		end
		local head = S.part({ size = Vector3.new(1.8, 1.6, 2.4), color = wood, mat = "Wood", life = L })
		local snout = S.part({ size = Vector3.new(1.2, 0.9, 1.2), color = wood, mat = "Wood", life = L })
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = GOLD, neon = true, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = GOLD, neon = true, life = L }),
		}
		local horn = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = WHITE, life = L })
		-- ext: 0 collo ritirato, 1 la testa arriva al nemico
		local T = P + UP * 2.6 - d * 1.2
		local st = { ext = 0 }
		S.loop(function()
			if not (head.Parent and model.Parent) then
				return false
			end
			local hp = prow:Lerp(T, st.ext) + UP * math.sin(st.ext * math.pi) * 2.5
			for i = 1, NS do
				local a = prow:Lerp(hp, (i - 1) / NS)
				local b = prow:Lerp(hp, i / NS)
				local len = math.max(0.3, (b - a).Magnitude)
				segs[i].Size = Vector3.new(1.1 - i * 0.08, 1.1 - i * 0.08, len)
				segs[i].CFrame = CFrame.lookAt((a + b) / 2, b + d * 0.01)
			end
			local cf = CFrame.lookAt(hp, hp + d)
			head.CFrame = cf
			snout.CFrame = cf * CFrame.new(0, -0.2, -1.6)
			eyes[1].CFrame = cf * CFrame.new(-0.6, 0.5, -0.9)
			eyes[2].CFrame = cf * CFrame.new(0.6, 0.5, -0.9)
			horn.CFrame = cf * CFrame.new(0, 1.2, 0.4) * CFrame.Angles(-0.5, 0, 0)
			return true
		end, L)
		S.say(model, "CRIIIC...", wood, 0.6)
		S.anim(0.5, function(a)
			st.ext = 0.85 * S.ease.out(a)
		end)
		S.warn(P, 3.5, 0.6, c)
		local function rap(at, word, dmg)
			G.after(at, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.12, function(a)
					st.ext = 0.85 + 0.15 * math.sin(a * math.pi)
				end)
				S.show("label", T + UP * 3, { tx = word, c = WHITE, size = 0.9 })
				S.hit(me, P, 3.5, dmg * k, { knock = 4, fx = item.fx, bag = rec })
			end, "drakkar toc")
		end
		rap(0.6, "TOC!", 2)
		rap(0.9, "TOC!", 2)
		G.after(1.1, function()
			S.say(head, "C'E' NESSUNO?", GOLD, 0.6)
			S.warn(P, 4, 0.75, c)
			-- carica all'indietro
			S.anim(0.5, function(a)
				st.ext = 0.85 - 0.45 * S.ease.out(a)
			end)
		end, "drakkar")
		G.after(1.85, function()
			if not (me.alive and S.alive(rec)) then
				me.busy = nil
				return
			end
			S.anim(0.12, function(a)
				st.ext = 0.4 + 0.6 * a
			end, function()
				S.show("label", P + UP * 6, { tx = "BONK!", c = red, size = 1.4 })
				S.shake(P, 0.4)
				S.fx("poof", { c = WHITE, pos = P + UP * 2, r = 3 })
				S.hit(me, P, 4, 9 * k, { knock = 32, up = 12, stun = 0.4, fx = item.fx, bag = rec })
			end)
		end, "drakkar")
		G.after(2.25, function()
			S.anim(0.35, function(a)
				st.ext = 1 - a
			end, function()
				for i = 1, NS do
					S.fade(segs[i], 0.2)
				end
				for _, p in ipairs({ head, snout, eyes[1], eyes[2], horn }) do
					S.fade(p, 0.2)
				end
			end)
			if model.Parent then
				S.say(model, "HURRA!", red, 0.6)
			end
			me.busy = nil
		end, "drakkar")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return knock(me, t, rec)
				end,
			}
		end,
	}
end
