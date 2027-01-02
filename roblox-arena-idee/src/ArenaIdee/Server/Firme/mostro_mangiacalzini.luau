-- MOSTRO MANGIACALZINI (stella N, summon): il mostriciattolo lilla e peloso che balza sui nemici resta.
-- Ogni tanto si ferma, annusa l'aria, "SNIFF SNIFF... CALZINI!", e sotto i piedi del nemico si accende il
-- cerchio. Poi addenta la punta del suo calzino e lo risucchia come uno spaghetto lunghissimo a righe,
-- "SLURRRP!", tirandoselo vicino. "GNAM!": il calzino sparisce e il nemico resta coi piedi nudi, lento e
-- infreddolito ("BRRR, PIEDI FREDDI!"). Il mostro fa un ruttino di pelucchi: "BURP... SCUSATE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 150, 235)
	local ICE = Color3.fromRGB(170, 220, 255)

	local function slurp(me, t, rec)
		local model = me.model
		if rec.sockBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.sockBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[1] or LILAC
		local cS1 = Color3.fromRGB(240, 80, 80)
		local cS2 = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local c = G.fxColor(item.fx, cM)
		local L = 3.2
		S.hold(me, L)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude > 0.01 then
			me.facing = d
		end
		S.say(model, "SNIFF SNIFF... CALZINI!", cM, 0.9)
		S.show("glyphs", model, { tx = "?!", c = cM, n = 4 })
		S.warn(P, 3, 0.75, c)
		S.pose(model, "Head", CFrame.Angles(-0.5, 0, 0), 0.4)
		local strand = S.part({ size = Vector3.new(0.7, 0.7, 1), color = cS1, mat = "Fabric", life = L, transp = 1 })
		local band = S.part({ size = Vector3.new(0.75, 0.75, 1), color = cS2, mat = "Fabric", life = L, transp = 1 })
		local caught = {}
		local st = { on = false }
		local function mouth()
			return G.pos(me) + UP * 1.8 + (me.facing or d) * 1.2
		end
		S.loop(function()
			if not (strand.Parent and me.alive and S.alive(rec)) then
				S.remove(strand)
				S.remove(band)
				return false
			end
			if st.on then
				local foot = (t.alive and G.pos(t) or P) - UP * 1.5
				local m = mouth()
				local len = (m - foot).Magnitude
				if len > 0.1 then
					local cf = CFrame.lookAt((m + foot) / 2, m)
					strand.Transparency = 0
					band.Transparency = 0
					strand.Size = Vector3.new(0.7, 0.7, len)
					strand.CFrame = cf
					band.Size = Vector3.new(0.75, 0.75, len * 0.3)
					band.CFrame = cf * CFrame.new(0, 0, len * 0.25)
				end
			end
			return true
		end, L)
		S.seq({
			{ 0.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.on = true
				S.pose(model, "Head", CFrame.Angles(0.2, 0, 0), 0.15)
				S.show("label", P + UP * 5, { tx = "SLURRRP!", c = cS1, size = 1.1 })
				local _, got = S.hit(me, P, 3, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #got do
					caught[#caught + 1] = got[i].u
				end
				S.warn(S.ground(mouth()), 3.5, 0.75, c)
				S.loop(function(dt, tt)
					if tt > 0.75 or not me.alive then
						return false
					end
					for i = 1, #caught do
						local v = caught[i]
						if v.alive then
							local dv = mouth() - G.pos(v)
							dv = Vector3.new(dv.X, 0, dv.Z)
							if dv.Magnitude > 3 then
								G.pull(v, dv.Unit * 14 * dt)
							end
						end
					end
					return true
				end, 1)
			end },
			{ 1.6, function()
				st.on = false
				S.remove(strand)
				S.remove(band)
				if not (S.alive(rec) and me.alive and model.Parent) then
					return
				end
				S.pose(model, "Head", CFrame.Angles(-0.3, 0, 0), 0.08)
				G.after(0.1, function()
					if model.Parent then
						S.pose(model, "Head", CFrame.new(), 0.1)
					end
				end, "mangiacalzini morso")
				S.show("label", mouth() + UP * 3, { tx = "GNAM!", c = cM, size = 1.3 })
				local sk = {}
				for i = 1, #caught do
					sk[caught[i]] = true
				end
				S.hit(me, S.ground(mouth()), 3.5, 7 * k, { knock = 12, fx = item.fx, bag = rec, skip = sk })
				for i = 1, #caught do
					local v = caught[i]
					if v.alive then
						S.hitOne(me, v, 7 * k, { knock = 12, slow = 2.5, fx = item.fx, bag = rec })
						S.say(v.model or G.pos(v), "BRRR, PIEDI FREDDI!", ICE, 1)
						S.show("glyphs", v, { tx = "*", c = ICE, n = 6 })
					end
				end
			end },
			{ 2.3, function()
				if model.Parent then
					S.say(model, "BURP... SCUSATE.", cM, 0.8)
					S.show("props", mouth(), { mode = "ball", c = cM, c2 = Color3.new(1, 1, 1), n = 8, size = 0.4 })
				end
			end },
			{ 3.3, function()
				rec.sockBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 0.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return slurp(me, t, rec)
				end,
			}
		end,
	}
end
