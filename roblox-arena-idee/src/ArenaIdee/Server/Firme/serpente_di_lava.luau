-- SERPENTE DI LAVA (stella M, summon): striscia, morde e brucia come sempre. Ogni tanto pero' si ferma e
-- grida "ACCENDO IL FORNELLO!": attorno al nemico disegna una SPIRALE di lava come la resistenza di una
-- piastra elettrica (il cerchio e' l'avviso). La piastra si scalda giro dopo giro, dal bordo al centro,
-- da grigia a rossa: "SCOTTA SCOTTA!", e lui saltella. Al centro diventa bianca: "TSSS!", e lo spara su.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLD = Color3.fromRGB(70, 55, 55)
	local HOT = Color3.fromRGB(255, 90, 20)
	local WHITE = Color3.fromRGB(255, 240, 200)
	local N = 14

	local function coil(me, t, rec)
		if rec.piastraBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.piastraBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cH = item.colors[1] or HOT
		local c = G.fxColor(item.fx, cH)
		local P = S.ground(G.pos(t))
		local L = 2.7
		local from = G.pos(me)
		local a0 = math.atan2(from.Z - P.Z, from.X - P.X)
		S.hold(me, 2.2)
		S.say(me.model, "ACCENDO IL FORNELLO!", cH, 0.8)
		local segs, at = {}, {}
		for i = 1, N do
			local f = (i - 1) / (N - 1)
			local ang = a0 + f * math.pi * 4
			local r = 5.5 - 5 * f
			at[i] = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * 0.4
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 0.8, 1.5), color = COLD, mat = "Slate", transp = 1, life = L })
		end
		-- drawn = quanti pezzi di spirale ci sono, heat = fin dove si e' scaldata, gone = dissolvenza finale
		local st = { drawn = 0, heat = 0, core = 0, gone = 0 }
		S.loop(function(dt, tt)
			if not segs[1].Parent then
				return false
			end
			for i = 1, N do
				local s = segs[i]
				if i <= st.drawn then
					s.Transparency = st.gone
					local hot = math.clamp(st.heat * N - (i - 1), 0, 1)
					local col = COLD:Lerp(cH, hot)
					if i >= N - 2 and st.core > 0 then
						col = cH:Lerp(WHITE, st.core)
					end
					s.Color = col
					s.Material = hot > 0.5 and Enum.Material.Neon or Enum.Material.Slate
					local wob = hot > 0 and math.sin(tt * 20 + i) * 0.08 or 0
					s.CFrame = CFrame.new(at[i] + UP * wob)
				end
			end
			return S.alive(rec)
		end, L)
		S.anim(0.4, function(a)
			st.drawn = math.floor(a * N + 0.5)
		end)
		S.warn(P, 5.5, 1.0, c)
		S.seq({
			{ 0.4, function()
				S.say(P + UP * 6, "SCALDO...", cH, 0.6)
				S.anim(0.9, function(a)
					st.heat = a
				end)
			end },
			{ 1.0, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCOTTA SCOTTA!", c = cH, size = 1.1 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(120, 110, 110), n = 6 })
				S.hit(me, P, 5.5, 3 * k, { knock = 4, up = 9, fx = item.fx, bag = rec })
				S.warn(P, 2.8, 0.7, WHITE)
			end },
			{ 1.3, function()
				S.anim(0.4, function(a)
					st.core = a
				end)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TSSS!", c = WHITE, size = 1.3 })
				S.fx("geyser", { c = cH, pos = P, r = 2.5 })
				S.flash(P + UP, WHITE, 6)
				S.hit(me, P, 2.8, 7 * k, { knock = 6, up = 20, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				S.anim(0.5, function(a)
					st.gone = a
				end)
			end },
			{ 2.4, function()
				rec.piastraBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return coil(me, t, rec)
				end,
			}
		end,
	}
end
