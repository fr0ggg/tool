-- MEDUSA SPAZIALE (stella L, summon): le due meduse fluttuano e fulminano dall'alto come sempre. Ogni tanto
-- si mettono d'accordo, "GIOCHIAMO?", volano ai due lati del nemico e si prendono per i tentacoli: tra loro
-- si accende una CORDA ELETTRICA e a terra la sua striscia (l'avviso). Poi girano la corda come a SALTA LA
-- CORDA, "UNO! DUE! TRE!", sempre piu' veloce: a ogni giro la corda frusta il terreno e chi non salta
-- prende la scossa. Al terzo giro la scossa e' grossa e lo fa saltare per forza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROSA = Color3.fromRGB(255, 90, 200)
	local CIANO = Color3.fromRGB(90, 230, 255)
	local WORDS = { "UNO!", "DUE!", "TRE!" }

	local function rope(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local mate
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive then
				mate = o
				break
			end
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or ROSA
		local cC = item.colors[2] or CIANO
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(target))
		local fwd = G.flatDir(me.pos, P)
		if fwd.Magnitude < 0.1 then
			fwd = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local A = S.ground(P + side * 7)
		local B = S.ground(P - side * 7)
		local L = 3.6
		S.hold(me, L)
		S.say(me.model, "GIOCHIAMO?", cR, 0.7)
		local star
		if mate then
			S.hold(mate, L)
			S.say(mate.model, "SI'!", cC, 0.6)
		else
			star = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cC, neon = true, life = L, cf = CFrame.new(B + UP * 6) })
		end
		local a0, b0 = me.pos, mate and mate.pos
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = a0:Lerp(A, S.ease.out(a))
			end
			if mate and mate.alive then
				mate.pos = b0:Lerp(B, S.ease.out(a))
			end
		end)
		local segs = {}
		for i = 1, 7 do
			segs[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c, neon = true, transp = 1, life = L })
		end
		local strip = S.part({ size = Vector3.new(1.6, 0.1, 14), color = c, neon = true, transp = 0.6, life = L, cf = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + side) })
		local st = { phi = math.pi, w = 0, on = false, passes = 0 }
		local function ends()
			local ea = (me.alive and (me.pos + UP * ((me.hover or 0) + 1))) or (A + UP * 7)
			local eb = (mate and mate.alive and (mate.pos + UP * ((mate.hover or 0) + 1))) or (B + UP * 6)
			return ea, eb
		end
		local function ropeAt(f, ea, eb)
			local base = ea:Lerp(eb, f)
			local R = math.max(2, (ea.Y + eb.Y) / 2 - P.Y - 0.3)
			return base + (UP * math.cos(st.phi) + fwd * math.sin(st.phi)) * (R * math.sin(math.pi * f))
		end
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			if not st.on then
				return S.alive(rec)
			end
			local before = st.phi
			st.phi = st.phi + st.w * dt
			local ea, eb = ends()
			local prev = ropeAt(0, ea, eb)
			for i = 1, #segs do
				local p = ropeAt(i / #segs, ea, eb)
				local s = segs[i]
				s.Transparency = 0.1
				s.Size = Vector3.new(0.3, 0.3, math.max(0.2, (p - prev).Magnitude))
				s.CFrame = CFrame.lookAt((p + prev) / 2, p)
				prev = p
			end
			-- la corda passa in basso: colpo
			if math.floor((before - math.pi) / (2 * math.pi)) < math.floor((st.phi - math.pi) / (2 * math.pi)) and st.passes < 3 and u.alive then
				st.passes = st.passes + 1
				local n = st.passes
				S.show("label", P + UP * 6, { tx = WORDS[n], c = (n == 3) and cR or c, size = (n == 3) and 1.4 or 1 })
				S.fx("bolt", { c = c, from = A + UP * 0.3, to = B + UP * 0.3 })
				if n < 3 then
					S.line(u, A + UP, B + UP, 1.6, 4 * k, { knock = 4, stun = 0.25, fx = item.fx, bag = rec })
				else
					S.line(u, A + UP, B + UP, 1.8, 7 * k, { knock = 6, up = 30, stun = 0.5, fx = item.fx, bag = rec })
					st.w = st.w * 0.4
				end
				st.w = st.w * 1.4
			end
			return S.alive(rec)
		end, L)
		G.after(0.5, function()
			if not S.alive(rec) then
				return
			end
			st.on = true
			S.warn(P, 3, 0.9, c)
			S.show("bolt", P + UP * 6, { c = c, n = 2 })
		end, "medusa corda")
		G.after(0.95, function()
			st.w = math.pi * 2 / 0.8
		end, "medusa gira")
		G.after(3.2, function()
			for i = 1, #segs do
				S.fade(segs[i], 0.25)
			end
			S.fade(strip, 0.25)
			if star then
				S.fade(star, 0.25)
			end
			if me.alive and me.model then
				S.say(me.model, "BZZ-BRAVO!", cR, 0.7)
			end
		end, "medusa fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.msN = (rec.msN or 0) + 1
			if rec.msN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 42,
				pause = 3.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return rope(me, t, rec)
				end,
			}
		end,
	}
end
