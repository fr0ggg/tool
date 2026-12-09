-- SPIRITELLO DELLA NEBBIA (stella M, summon): la nebbia che prende forma e tiene fermi i nemici resta. Ogni
-- tanto pero' lo spiritello fa un gioco di parole: "BANCO DI NEBBIA!". Attorno al nemico la nebbia diventa
-- un BANCO DI SCUOLA con la sedia (il cerchio e' l'avviso): la sedia gli scivola sotto, "SEDUTO!", e suona
-- la campanella: "COMPITO A SORPRESA!" tra mille punti di domanda. Il coperchio del banco si alza piano...
-- e si richiude di colpo: "SBAM!". Poi il banco torna nebbia: "PUFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOG = Color3.fromRGB(215, 220, 230)
	local DARK = Color3.fromRGB(160, 165, 180)

	local function desk(me, t, rec)
		if rec.bancoBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.bancoBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[1] or FOG
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 160, 255))
		local P = S.ground(G.pos(t))
		local f = G.flatDir(P, G.pos(me))
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local L = 2.8
		local function fog(size)
			return S.part({ size = size, color = cF, transp = 1, life = L })
		end
		local top = fog(Vector3.new(4, 0.5, 2.6))
		local lid = fog(Vector3.new(4, 0.3, 2.6))
		local legs = {}
		for i = 1, 4 do
			legs[i] = fog(Vector3.new(0.4, 2.4, 0.4))
		end
		local seat = fog(Vector3.new(2.4, 0.4, 2.2))
		local back = fog(Vector3.new(2.4, 2.4, 0.3))
		-- form = la nebbia che prende forma, chair = la sedia che scivola sotto, open = coperchio aperto
		local st = { form = 0, chair = 3, open = 0 }
		S.loop(function(dt, tt)
			if not top.Parent then
				return false
			end
			local tr = 1 - 0.65 * st.form
			local D = P + f * 2.2 + UP * (2.6 + math.sin(tt * 3) * 0.1)
			local base = CFrame.lookAt(D, D + f)
			top.CFrame = base
			lid.CFrame = base * CFrame.new(0, 0.4, -1.3) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, 0, 1.3)
			local lp = { Vector3.new(-1.7, -1.3, -1.1), Vector3.new(1.7, -1.3, -1.1), Vector3.new(-1.7, -1.3, 1.1), Vector3.new(1.7, -1.3, 1.1) }
			for i = 1, 4 do
				legs[i].CFrame = base * CFrame.new(lp[i])
				legs[i].Transparency = tr
			end
			local C = P - f * st.chair + UP * 1.4
			local cb = CFrame.lookAt(C, C + f)
			seat.CFrame = cb
			back.CFrame = cb * CFrame.new(0, 1.2, 1.1)
			top.Transparency = tr
			lid.Transparency = tr
			seat.Transparency = tr
			back.Transparency = tr
			return S.alive(rec)
		end, L)
		S.hold(me, 2.4)
		S.say(me.model, "BANCO DI NEBBIA!", cF, 0.8)
		S.show("smoke", P + UP * 2, { c = cF, n = 8 })
		S.anim(0.5, function(a)
			st.form = a
		end)
		S.warn(P, 3.5, 0.9, c)
		S.seq({
			{ 0.5, function()
				S.anim(0.35, function(a)
					st.chair = 3 - 2.6 * S.ease.out(a)
				end)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SEDUTO!", c = DARK, size = 1 })
				S.hit(me, P, 3.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
			end },
			{ 1.05, function()
				S.say(top, "DRIIIN! COMPITO A SORPRESA!", Color3.new(1, 1, 1), 0.8)
				S.show("glyphs", P + UP * 3, { tx = "?", c = c, n = 8, mode = "swirl" })
				S.warn(P, 3.8, 0.7, c)
				S.anim(0.55, function(a)
					st.open = 1.4 * S.ease.out(a)
				end)
			end },
			{ 1.75, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.1, function(a)
					st.open = 1.4 * (1 - a)
				end)
				S.show("label", P + UP * 7, { tx = "SBAM!", c = cF, size = 1.4 })
				S.shake(P, 0.4)
				S.hit(me, P, 3.8, 7 * k, { knock = 24, up = 8, stun = 0.3, fx = item.fx, bag = rec })
			end },
			{ 2.1, function()
				S.show("smoke", P + UP * 2, { c = cF, n = 10 })
				S.say(P + UP * 5, "PUFF!", cF, 0.5)
				for _, p in ipairs({ top, lid, seat, back, legs[1], legs[2], legs[3], legs[4] }) do
					S.fade(p, 0.4)
				end
			end },
			{ 2.5, function()
				rec.bancoBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return desk(me, t, rec)
				end,
			}
		end,
	}
end
