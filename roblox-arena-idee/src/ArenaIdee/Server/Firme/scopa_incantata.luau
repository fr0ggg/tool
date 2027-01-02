-- SCOPA INCANTATA (stella G, summon): le tre scope marciano e caricano come sempre, ma ogni tanto fanno
-- le GRANDI PULIZIE DI PRIMAVERA: sotto il nemico si stende un tappeto a righe (il cerchio avvisa) e le
-- scope gli si mettono intorno. Poi lo sbattono come un tappeto vecchio: "PAM! PAM! PAM!", ogni colpo
-- fa saltare chi c'e' sopra in una nuvola di polvere, e l'ultimo "SPOLVERATO!" lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(210, 195, 165)
	local RUG = Color3.fromRGB(170, 50, 60)
	local MAGIC = Color3.fromRGB(190, 120, 255)

	local function brooms(rec)
		local out = {}
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o.alive and not o.busy and o.model and o.model.Parent then
				out[#out + 1] = o
			end
		end
		return out
	end

	local function beat(me, t, rec)
		if me.busy or not (t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, MAGIC)
		local P = S.ground(G.pos(t))
		local list = brooms(rec)
		if #list == 0 then
			return false
		end
		local d = G.flatDir(G.pos(me), P)
		local rug = S.part({ size = Vector3.new(7, 0.15, 9), color = item.colors[2] or RUG, mat = "Fabric", life = 2.8, cf = S.face(P + UP * 0.08, d) })
		for i = -1, 1 do
			S.part({ size = Vector3.new(7.05, 0.17, 0.6), color = DUST, mat = "Fabric", life = 2.8, cf = rug.CFrame * CFrame.new(0, 0, i * 3) })
		end
		S.warn(P, 4.5, 1.9, c)
		S.say(me.model, "PULIZIE DI PRIMAVERA!", c, 0.9)
		local spots = {}
		for i = 1, #list do
			local b = list[i]
			b.busy = true
			S.hold(b, 2.6)
			local a = (i / #list) * math.pi * 2
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5.5)
			local from = b.pos
			S.anim(0.6, function(x)
				if b.alive then
					b.pos = S.ground(from:Lerp(spots[i], S.ease.out(x)))
					b.facing = G.flatDir(b.pos, P)
				end
			end)
		end
		-- tre colpi da tappeto
		for n = 1, 3 do
			local last = n == 3
			G.after(0.5 + n * 0.4, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, #list do
					local b = list[i]
					if b.alive then
						S.anim(0.3, function(x)
							if b.alive then
								b.hover = 4 * math.sin(x * math.pi)
							end
						end)
					end
				end
				G.after(0.2, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 5, { tx = last and "SPOLVERATO!" or "PAM!", c = last and c or DUST, size = last and 1.3 or 0.9 })
					S.show("smoke", P, { c = DUST, n = last and 10 or 5 })
					if rug.Parent then
						rug.CFrame = rug.CFrame * CFrame.new(0, 0.3, 0)
						G.after(0.08, function()
							if rug.Parent then
								rug.CFrame = rug.CFrame * CFrame.new(0, -0.3, 0)
							end
						end, "scopa_incantata")
					end
					S.hit(me, P, 4.5, (last and 6 or 3) * k, { knock = last and 45 or 0, up = last and 40 or 18, fx = item.fx, bag = rec })
				end, "scopa_incantata")
			end, "scopa_incantata")
		end
		G.after(2.4, function()
			for i = 1, #list do
				list[i].busy = nil
				list[i].hover = 0
			end
			S.fade(rug, 0.3)
		end, "scopa_incantata")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 0.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return beat(me, t, rec)
				end,
			}
		end,
	}
end
