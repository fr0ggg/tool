-- VIDEO DI GATTINI (stella O, summon): i tre gattini virali saltano addosso ai nemici come sempre. Ogni
-- tanto accanto al nemico cade una SCATOLA di cartone: "UNA SCATOLA!". Il gattino ci si tuffa dentro, "SE
-- CI ENTRO, CI STO!", e la scatola comincia a tremare (il cerchio e' l'avviso)... poi le alette si
-- spalancano e lui balza fuori sul nemico: "MIAO!". Chi lo vede si intenerisce e per un po' smette di
-- lottare, mentre il contatore del video impazzisce: "+1000 ♥".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(196, 150, 95)
	local DARK = Color3.fromRGB(150, 105, 60)
	local PINK = Color3.fromRGB(255, 130, 180)

	local function boxTrick(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		-- i gattini fanno il trucco a turno, non tutti e tre insieme
		if G.now() < (rec.boxT or 0) then
			return false
		end
		rec.boxT = G.now() + 2.4
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local B = P - d * 4.5
		local s = 3
		local L = 2.9
		S.hold(me, 2.6)
		local box = S.part({ size = Vector3.new(s, s * 0.8, s), color = CARD, mat = "Cardboard", life = L })
		local flapL = S.part({ size = Vector3.new(s / 2, 0.15, s), color = DARK, mat = "Cardboard", life = L })
		local flapR = S.part({ size = Vector3.new(s / 2, 0.15, s), color = DARK, mat = "Cardboard", life = L })
		-- y = altezza della caduta, shake = tremolio, open = alette aperte (0..1)
		local st = { y = 22, shake = 0, open = 0 }
		local face = CFrame.lookAt(B, B + d)
		S.loop(function(dt, tt)
			if not box.Parent then
				return false
			end
			local wob = math.sin(tt * 40) * 0.12 * st.shake
			local cf = face * CFrame.new(0, s * 0.4 + st.y, 0) * CFrame.Angles(0, 0, wob)
			box.CFrame = cf
			local ang = st.open * 2.2
			flapL.CFrame = cf * CFrame.new(-s / 2, s * 0.4, 0) * CFrame.Angles(0, 0, ang) * CFrame.new(s / 4, 0, 0)
			flapR.CFrame = cf * CFrame.new(s / 2, s * 0.4, 0) * CFrame.Angles(0, 0, -ang) * CFrame.new(-s / 4, 0, 0)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = 22 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = B, r = 2 })
		end)
		S.say(me.model, "UNA SCATOLA!", CARD, 0.7)
		local start = me.pos
		S.seq({
			{ 0.35, function()
				st.open = 0.6
				S.anim(0.35, function(a)
					if me.alive then
						me.pos = start:Lerp(B, a)
					end
				end, function()
					st.open = 0
					S.say(box, "SE CI ENTRO, CI STO!", c, 0.8)
				end)
			end },
			{ 0.8, function()
				st.shake = 1
				S.warn(P, 4, 1, c)
				S.show("glyphs", B + UP * 3, { tx = "?!", c = CARD, n = 4, mode = "rise" })
			end },
			{ 1.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.shake = 0
				S.anim(0.2, function(a)
					st.open = a
				end)
				S.fx("jump", { c = c, pos = B })
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = B:Lerp(P - d * 1.2, a)
					end
				end)
			end },
			{ 2.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(me.model, "MIAO!", c, 0.7)
				S.show("label", P + UP * 6, { tx = "+1000 ♥", c = PINK, size = 1.1 })
				S.show("glyphs", P + UP * 4, { tx = "♥", c = PINK, n = 8, mode = "burst" })
				local _, list = S.hit(me, P, 4, 7 * k, { knock = 10, up = 6, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "charm", 1.5, 1, me)
				end
				S.fade(box, 0.5)
				S.fade(flapL, 0.4)
				S.fade(flapR, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.6,
				fn = function(me, t)
					return boxTrick(me, t, rec)
				end,
			}
		end,
	}
end
