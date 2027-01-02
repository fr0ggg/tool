-- ESODO ESTIVO (stella R, summon): la colonna di auto cariche di valigie carica a clacson spiegati, come
-- sempre. Ogni tanto un'auto si ferma e dal sedile dietro: "SIAMO ARRIVATI?". Sopra il nemico compare un
-- CALENDARIO da muro che sfoglia i giorni, "1 AGOSTO"... "8 AGOSTO"... "15 AGOSTO!": sul giorno compare il
-- BOLLINO NERO del traffico (il cerchio e' l'avviso), si stacca e gli piomba addosso come un adesivo gigante:
-- "SPLAT! TUTTI IN CODA!", e lui resta incollato per terra. "PARTENZE INTELLIGENTI!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 240)
	local RED = Color3.fromRGB(220, 50, 50)
	local BLACK = Color3.fromRGB(20, 20, 22)
	local DAYS = { "1 AGOSTO", "8 AGOSTO", "15 AGOSTO!" }

	local function sticker(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- una sola auto alla volta fa la scenetta
		if G.now() < (rec.bollinoT or 0) then
			return false
		end
		rec.bollinoT = G.now() + 6
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		S.hold(me, 2.6)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local L = 3.2
		local H = 8
		local board = S.part({ size = Vector3.new(4.6, 5, 0.2), color = PAPER, life = L })
		local head = S.part({ size = Vector3.new(4.6, 1.2, 0.3), color = cA, life = L })
		local page = S.part({ size = Vector3.new(4.4, 4.6, 0.1), color = PAPER, life = L })
		local dot = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2, 2), color = BLACK, transp = 1, life = L })
		local st = { y = H + 14, flip = 0, dot = nil, dr = 1 }
		S.loop(function()
			if not board.Parent then
				return false
			end
			local f = S.face(P + UP * st.y, -d)
			board.CFrame = f
			head.CFrame = f * CFrame.new(0, 3, 0)
			-- la pagina si sfoglia girando attorno al bordo in alto
			page.CFrame = f * CFrame.new(0, 2.4, -0.15) * CFrame.Angles(-st.flip * math.pi * 0.9, 0, 0) * CFrame.new(0, -2.3, 0)
			if st.dot then
				dot.Size = Vector3.new(0.15, 2 * st.dr, 2 * st.dr)
				dot.CFrame = st.dot
			else
				dot.CFrame = f * CFrame.new(0, -0.3, -0.25) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return S.alive(rec)
		end, L)
		S.say(model, "SIAMO ARRIVATI?", cA, 0.8)
		S.anim(0.3, function(a)
			st.y = H + 14 * (1 - S.ease.out(a))
		end)
		for i = 1, 3 do
			G.after(0.15 + i * 0.3, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.18, function(a)
					st.flip = a
				end, function()
					st.flip = 0
				end)
				S.show("label", P + UP * (H + 4), { tx = DAYS[i], c = (i == 3) and cA or BLACK, size = 0.6 + i * 0.15 })
			end, "esodo pagina")
		end
		S.seq({
			{ 1.0, function()
				if not S.alive(rec) then
					return
				end
				dot.Transparency = 0
				S.show("bubble", P + UP * (H + 3), { tx = "BOLLINO NERO!", c = BLACK })
				S.warn(P, 4, 1, c)
			end },
			{ 1.35, function()
				local from = dot.CFrame.Position
				S.anim(0.6, function(a)
					local p = from:Lerp(P + UP * 0.15, a * a)
					st.dot = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2 * a + (1 - a) * 0.3) * CFrame.Angles(0, a * 6, 0)
					st.dr = 1 + 1.4 * a
				end)
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.dot = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				S.show("label", P + UP * 5, { tx = "SPLAT! TUTTI IN CODA!", c = cA, size = 1.1 })
				S.shake(P, 0.3)
				local n, list = S.hit(me, P, 4, 10 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.6)
				end
			end },
			{ 2.3, function()
				S.show("bubble", P + UP * 5, { tx = "PARTENZE INTELLIGENTI!", c = cA })
				S.fade(board, 0.4)
				S.fade(head, 0.4)
				S.fade(page, 0.4)
			end },
			{ 2.8, function()
				S.fade(dot, 0.35)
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
				every = 7,
				range = 32,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return sticker(me, t, rec)
				end,
			}
		end,
	}
end
